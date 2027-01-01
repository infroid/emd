import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/allergy_sheet.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/chart.dart';
import '../../shared/check_row.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';
import '../../shared/ward.dart';

/// Checks somebody who comes to a bed: allergies, pain, falls, skin, belongings. For somebody who lies there already it is the short check of
/// the shift. Nobody is taken in before the allergies were asked. The questions are for a clinician to confirm.
class NuFirstScreen extends ConsumerStatefulWidget {
  const NuFirstScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  ConsumerState<NuFirstScreen> createState() => _NuFirstScreenState();
}

class _NuFirstScreenState extends ConsumerState<NuFirstScreen> with Busy {
  double? _pain;
  final _falls = <String>{};
  bool _sore = false;
  String _where = '', _things = '';

  void _askAllergies(WardBed b) => context.sheet<void>(
    (_) => AllergySheet(
      b.name,
      allergiesOf(b.allergy),
      save: (now) => ref.read(wardProvider.notifier).allergies(b.no, now),
    ),
  );

  Future<void> _save(WardBed b) async {
    final w = context.words, now = ref.read(clockProvider).now(), by = seatOf(RoleScope.of(context)).person;
    final check = Assessment(
      now,
      by,
      pain: _pain!.round(),
      falls: {..._falls},
      sore: _sore ? _where.trim() : '',
      things: _things.trim(),
    );
    final ok = await attempt(() async {
      await ref.read(assessmentsProvider.notifier).save(b.no, check);
      if (b.isExpected) await ref.read(wardProvider.notifier).takeIn(b.no, allergy: b.allergy);
    });
    if (!ok || !mounted) return;
    context.toast(b.isExpected ? w.nurseTakenIn(b.name!) : w.saved);
    b.isExpected ? context.swap('nuVitals', {'id': b.no}) : context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, b = ref.watch(wardProvider).value?.where((b) => b.no == widget.id).firstOrNull;
    final first = b?.isExpected ?? false, asked = b?.allergy != null;
    final ready = asked && _pain != null && (!_sore || _where.trim().isNotEmpty);
    final before = ref.watch(assessmentsProvider).value?[widget.id];
    return CarePage(
      first ? w.nurseFirstCheck : w.checkShift,
      sub: b?.name == null ? w.nurseBed(widget.id) : '${w.nurseBed(widget.id)}, ${b!.name}',
      value: ref.watch(wardProvider),
      retry: () => ref.invalidate(wardProvider),
      panes: (context, _) => [
        if (b?.name == null)
          Pane([EmdEmpty(w.nurseNobody, obj: Obj.bed)])
        else
          Pane(
            [
              EmdSlab(
                children: [
                  EmdRow(
                    context.allergyLine(allergiesOf(b!.allergy)),
                    obj: Obj.allergy,
                    danger: b.allergy?.isNotEmpty ?? false,
                    sub: asked ? null : w.nurseAskFirst,
                    subTone: Tone.warn,
                    onPressed: () => _askAllergies(b),
                  ),
                  if (before != null) CheckRow(before),
                ],
              ),
              EmdSection(w.nursePain),
              EmdSlab.pad(
                children: [
                  EmdSlider(
                    value: _pain ?? 0,
                    label: w.nursePain,
                    say: (n) => w.nursePainOf(n.round()),
                    onChanged: (n) => setState(() => _pain = n),
                  ),
                  if (_pain == null) EmdButton.quiet(w.checkNoPain, onPressed: () => setState(() => _pain = 0)),
                ],
              ),
              EmdSection(w.nurseFalls),
              EmdSlab(
                children: [
                  for (final q in fallQuestions)
                    EmdRow(
                      w.checkFall(q),
                      picked: _falls.contains(q),
                      many: true,
                      onPressed: () => setState(() => _falls.contains(q) ? _falls.remove(q) : _falls.add(q)),
                    ),
                  EmdRow(
                    w.nurseSore,
                    end: EmdSwitch(label: w.nurseSore, on: _sore, onChanged: (on) => setState(() => _sore = on)),
                  ),
                ],
              ),
              if (_falls.isNotEmpty) ...[
                const Gap.s(),
                EmdStateLine(w.nurseMayFall, icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
              ],
              if (_sore) ...[
                const Gap(),
                EmdField(
                  w.nurseSoreWhere,
                  capitals: TextCapitalization.sentences,
                  onChanged: (t) => setState(() => _where = t),
                ),
              ],
              if (first) ...[
                const Gap(),
                EmdField(
                  w.nurseThings,
                  capitals: TextCapitalization.sentences,
                  onChanged: (t) => setState(() => _things = t),
                ),
              ],
            ],
            foot: [EmdButton(first ? w.nurseTakeInVitals : w.save, onPressed: ready && !busy ? () => _save(b) : null)],
          ),
      ],
    );
  }
}
