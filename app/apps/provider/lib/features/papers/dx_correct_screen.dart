import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/line_form.dart';
import '../../shared/patient_words.dart';
import '../../shared/prescription_words.dart';
import '../../shared/records.dart';
import '../../shared/signed_rx.dart';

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

  bool get _changed => _lines?.any((l) => l.$1 != l.$2) ?? false;

  Future<void> _open(SignedRx rx, int? at) async {
    final lines = _lines!, before = at == null ? null : lines[at];
    final answer = await context.sheet<(PrescribedMedicine?,)>((_) => _LineSheet(rx, before?.$2));
    if (answer == null || !mounted) return;
    setState(() {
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
      ],
      action: w.papersSignVersion(number),
    );
    if (!sure || !mounted) return;
    final version = RxVersion(
      number,
      ref.read(clockProvider).now(),
      medicines: [for (final (_, now) in _lines!) ?now],
      diagnoses: now.diagnoses,
      tests: now.tests,
      testsInMonths: now.testsInMonths,
      advice: now.advice,
      nextVisitInDays: now.nextVisitInDays,
      why: w.papersWrong(_why!),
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
        _lines ??= [for (final m in rx.now.medicines) (m, m)];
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

/// One line in the form of a prescription. A medicine that clashes with an allergy does not come back from here. It answers with the new
/// line, or with nothing in it when the line is taken off.
class _LineSheet extends StatefulWidget {
  const _LineSheet(this.rx, this.start);
  final SignedRx rx;
  final PrescribedMedicine? start;

  @override
  State<_LineSheet> createState() => _LineSheetState();
}

class _LineSheetState extends State<_LineSheet> {
  String? _allergy;

  void _save(PrescribedMedicine m) {
    final hit = widget.rx.allergies.names.where((a) => allergyHits(a, m.name)).firstOrNull;
    if (hit != null) return setState(() => _allergy = hit);
    context.closeSheet<(PrescribedMedicine?,)>((m,));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, start = widget.start;
    return LineForm(
      title: start?.fullName ?? w.papersAdd,
      start: start,
      action: w.save,
      nameError: _allergy == null ? null : w.papersAllergic(_allergy!),
      onSave: _save,
      onRemove: start == null ? null : () => context.closeSheet<(PrescribedMedicine?,)>((null,)),
    );
  }
}
