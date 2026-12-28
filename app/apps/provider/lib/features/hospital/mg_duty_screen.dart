import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'people_controller.dart';

/// Are there enough nurses tonight? Each number is who is here against who is needed.
class MgDutyScreen extends ConsumerStatefulWidget {
  const MgDutyScreen({super.key});

  @override
  ConsumerState<MgDutyScreen> createState() => _MgDutyScreenState();
}

class _MgDutyScreenState extends ConsumerState<MgDutyScreen> with Busy {
  Shift _shift = Shift.night;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.hospitalDuty,
      root: true,
      value: ref.watch(dutyProvider),
      retry: () => ref.invalidate(dutyProvider),
      panes: (context, duty) {
        if (duty.rows.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoWards, obj: Obj.people)]),
          ];
        }
        final gap = duty.gaps.firstOrNull;
        return [
          Pane([
            if (!context.wide) ...[
              EmdSeg(
                label: w.hospitalShift,
                options: [for (final s in Shift.values) (s, w.hospitalShiftName(s.name))],
                chosen: _shift,
                onChanged: (s) => setState(() => _shift = s),
              ),
              const Gap(),
            ],
            EmdTable<DutyRow>(
              rows: duty.rows,
              columns: [
                EmdCol(w.hospitalWard, (r) => EmdCell(r.ward, strong: true)),
                for (final s in Shift.values) EmdCol(w.hospitalShiftName(s.name), (r) => _cell(context, r.shifts[s]!)),
              ],
              row: (r) {
                final (here, need) = r.shifts[_shift]!;
                return EmdRow(
                  r.ward,
                  under: [const Gap.s(), _bar(context, here, need)],
                  value: '$here/$need',
                  valueTone: here < need ? Tone.bad : Tone.plain,
                );
              },
            ),
          ], flex: 3),
          Pane([
            if (gap == null)
              EmdEmpty(w.hospitalAllHere, obj: Obj.smile)
            else ...[
              EmdSection(w.hospitalShort(gap.$1), first: context.wide),
              EmdSlab(
                children: [
                  for (final f in DutyKeeper.free)
                    EmdRow(
                      f,
                      lead: PatientFace(f),
                      sub: duty.asked ? w.hospitalAsked : w.hospitalRested,
                      subTone: duty.asked ? Tone.act : Tone.muted,
                    ),
                ],
              ),
              const Gap(),
              EmdButton(
                duty.asked ? w.hospitalFirstYes : w.hospitalAskAll(DutyKeeper.free.length),
                wide: true,
                onPressed: busy || duty.asked ? null : () => attempt(ref.read(dutyProvider.notifier).ask),
              ),
            ],
          ], flex: 2),
        ];
      },
    );
  }

  Widget _cell(BuildContext context, (int, int) n) => Row(
    children: [
      SizedBox(width: 40, child: EmdCell('${n.$1}/${n.$2}', tone: n.$1 < n.$2 ? Tone.bad : Tone.plain)),
      Expanded(child: _bar(context, n.$1, n.$2)),
      const SizedBox(width: 24),
    ],
  );

  Widget _bar(BuildContext context, int here, int need) => EmdDayBar([
    for (var i = 0; i < need; i++) i < here ? BarPart.now : BarPart.bad,
  ], label: context.words.hospitalHere(here, need));
}
