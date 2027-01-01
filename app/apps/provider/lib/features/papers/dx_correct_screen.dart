import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/allergies.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/prescription_words.dart';
import '../../shared/records.dart';
import '../../shared/signed_rx.dart';
import 'widgets/correct_line.dart';
import 'widgets/correct_rest.dart';

/// Something on a signed prescription was wrong. The correction is signed as a version of its own, and everybody who has the old one is
/// told. Whether that is the right way to correct one in India is for a lawyer to confirm.
class DxCorrectScreen extends ConsumerStatefulWidget {
  const DxCorrectScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<DxCorrectScreen> createState() => _DxCorrectScreenState();
}

class _DxCorrectScreenState extends ConsumerState<DxCorrectScreen> with Busy {
  static const _reasons = ['dose', 'medicine', 'days', 'missing', 'other'];
  String? _why;

  /// Each line as it was and as it is now. Null as it was: added here. Null now: taken off.
  List<(PrescribedMedicine? was, PrescribedMedicine? now)>? _lines;

  /// Diagnosis, tests, advice and next visit, as they were and as they are now.
  late Map<RestPart, String> _wasRest, _rest;

  /// What is given although the check said something, and why, by the name of the medicine.
  final Map<String, String> _inSpite = {};

  bool get _changed =>
      (_lines?.any((l) => l.$1 != l.$2) ?? false) || RestPart.values.any((p) => _wasRest[p] != _rest[p]);

  Future<void> _open(SignedRx rx, int? at) async {
    final lines = _lines!, before = at == null ? null : lines[at];
    final others = [
      for (final (i, (_, now)) in lines.indexed)
        if (i != at) ?now,
    ];
    final allergies = {...rx.allergies.names, ...?ref.read(allergiesProvider).value?.of(rx.person).names};
    final answer = await context.sheet<CorrectedLine>(
      (_) => CorrectLineSheet(rx, before?.$2, others: others, allergies: allergies),
    );
    if (answer == null || !mounted) return;
    setState(() {
      _inSpite.remove((answer.$1 ?? before!.$1)?.name);
      if (answer.$2 case final why?) _inSpite[answer.$1!.name] = why;
      if (at == null) {
        lines.add((null, answer.$1));
      } else if (before!.$1 == null && answer.$1 == null) {
        lines.removeAt(at);
      } else {
        lines[at] = (before.$1, answer.$1);
      }
    });
  }

  Future<void> _sign(SignedRx rx) async {
    final w = context.words, now = rx.now, number = now.number + 1;
    final sure = await context.sure(
      w.papersSignVersionSure(number, context.firstNameOf(rx.name)),
      signs: [
        for (final (was, now) in _lines!)
          if (was != now)
            SignItem(
              now == null ? w.papersTakenOff(was!.fullName) : '${now.fullName}, ${context.doseOf(now)}',
              obj: (now ?? was!).obj,
            ),
        for (final part in RestPart.values)
          if (_wasRest[part] != _rest[part])
            SignItem('${part.name(w)}: ${restShown(context, part, _rest[part]!) ?? w.papersOff}', obj: part.obj),
      ],
      action: w.papersSignVersion(number),
    );
    if (!sure || !mounted) return;
    final version = versionOf(
      w,
      now,
      _rest,
      at: ref.read(clockProvider).now(),
      why: w.papersWrong(_why!),
      medicines: [for (final (_, now) in _lines!) ?now],
      inSpite: {...now.inSpite, ..._inSpite},
    );
    final off = [
      for (final (was, _) in _lines!)
        if (was != null && !version.medicines.any((m) => sameMedicine(m.name, was.name))) was.name,
    ];
    final done = await attempt(() async {
      await ref.read(signedRxProvider.notifier).correct(rx.id, version);
      for (final name in off) {
        await ref.read(filesProvider.notifier).stop(rx.person, name);
      }
    });
    if (!done || !mounted) return;
    context
      ..toast(w.papersNewVersion(number))
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.papersCorrect,
      note: w.papersAllSeeIt,
      value: ref.watch(signedRxProvider),
      retry: () => ref.invalidate(signedRxProvider),
      panes: (context, all) {
        final rx = all.where((r) => r.id == widget.id).firstOrNull;
        if (rx == null) {
          return [
            Pane([EmdEmpty(w.papersNotFound, obj: Obj.prescription)]),
          ];
        }
        if (_lines == null) {
          _lines = [for (final m in rx.now.medicines) (m, m)];
          _wasRest = _rest = restOf(w, rx.now, context.say.now.indiaDay);
        }
        return [
          Pane([
            EmdSection(w.papersWhatWrong, first: true),
            EmdPills<String>(
              label: w.papersWhatWrong,
              options: [for (final r in _reasons) (r, w.papersWrong(r))],
              chosen: {?_why},
              onChanged: (r) => setState(() => _why = r),
            ),
          ], flex: 2),
          Pane(
            [
              EmdSection(w.papersMedicines, first: context.wide, action: w.papersAdd, onAction: () => _open(rx, null)),
              EmdSlab(children: [for (final (i, line) in _lines!.indexed) _line(context, rx, i, line)]),
              EmdSection(w.papersAlso),
              CorrectRest(_wasRest, _rest, onChanged: (p, t) => setState(() => _rest = {..._rest, p: t})),
              if (rx.openedByPharmacy case final at?) ...[
                const Gap(),
                EmdNote(
                  w.papersCallToo(context.firstNameOf(rx.name)),
                  title: w.papersPharmacyOpened(context.say.dayTime(at)),
                  tone: Tone.warn,
                ),
              ],
            ],
            flex: 3,
            foot: [
              EmdButton(
                w.papersSignVersion(rx.now.number + 1),
                icon: EmdIcons.pen,
                onPressed: busy || !_changed || _why == null ? null : () => _sign(rx),
              ),
            ],
          ),
        ];
      },
    );
  }

  Widget _line(BuildContext context, SignedRx rx, int at, (PrescribedMedicine?, PrescribedMedicine?) line) {
    final w = context.words;
    final (was, now) = line;
    final shown = (now ?? was)!;
    return EmdRow(
      shown.fullName,
      obj: shown.obj,
      fact: now == null
          ? w.papersOff
          : was == null
          ? w.papersNew
          : was == now
          ? null
          : w.papersWas([was.fullName, context.doseOf(was)].join(', ')),
      subTone: was == now ? Tone.muted : Tone.warn,
      sub: now == null ? null : [context.doseOf(now), ?context.lengthOf(now)?.toLowerCase()].join(', '),
      onPressed: () => _open(rx, at),
    );
  }
}
