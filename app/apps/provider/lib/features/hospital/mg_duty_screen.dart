import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/duty.dart';
import '../../shared/patient_words.dart';
import 'widgets/leaves_sheet.dart';

/// Are there enough nurses tonight? Each number is who is here against who is needed.
class MgDutyScreen extends ConsumerStatefulWidget {
  const MgDutyScreen({super.key});

  @override
  ConsumerState<MgDutyScreen> createState() => _MgDutyScreenState();
}

class _MgDutyScreenState extends ConsumerState<MgDutyScreen> with Busy {
  Shift _shift = Shift.night;

  Future<void> _leaves() => context.sheet<void>((_) => const LeavesSheet());

  /// Their names, for whoever has to call one of them.
  void _who(DutyRow r, Shift shift, List<String> names) {
    final w = context.words;
    final (here, need) = r.shifts[shift]!;
    context.sheet<void>(
      (_) => EmdSheet(
        title: '${r.ward}, ${w.hospitalShiftName(shift.name)}',
        sub: w.hospitalHere(here, need),
        children: [
          EmdSlab(children: [for (final n in names) EmdRow(n, lead: PatientFace(n))]),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.hospitalDuty,
      root: true,
      value: ref.watch(dutyProvider),
      retry: () => ref.invalidate(dutyProvider),
      acts: [
        Act(w.hospitalWeek, EmdIcons.calendar3, () => context.open('mgWeek')),
        Act(w.hospitalLeaveAsks(ref.watch(dutyProvider).value?.waiting.length ?? 0), EmdIcons.inbox, _leaves),
      ],
      panes: (context, duty) {
        if (duty.rows.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoWards, obj: Obj.roster)]),
          ];
        }
        final gap = duty.gaps.firstOrNull, free = [if (gap != null) ...duty.rested(gap.$1, gap.$2)];
        return [
          Pane([
            ...[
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
              onOpen: (r) => _who(r, _shift, duty.here(r.ward, _shift)),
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
                  onPressed: () => _who(r, _shift, duty.here(r.ward, _shift)),
                );
              },
            ),
          ], flex: 3),
          Pane([
            if (gap == null)
              EmdEmpty(w.hospitalAllHere, obj: Obj.smile)
            else ...[
              EmdSection(w.hospitalShort(gap.$1), first: context.wide),
              if (free.isEmpty)
                EmdNote(w.hospitalNobodyRested, tone: Tone.warn)
              else
                EmdSlab(
                  children: [
                    for (final f in free)
                      EmdRow(
                        f.person,
                        lead: PatientFace(f.person),
                        sub: duty.asked
                            ? w.hospitalAsked
                            : (f.hours == null ? w.hospitalRestDays : w.hospitalRestHours(f.hours!)),
                        subTone: duty.asked ? Tone.act : Tone.muted,
                      ),
                  ],
                ),
              if (free.isNotEmpty) ...[
                const Gap(),
                EmdButton(
                  duty.asked ? w.hospitalFirstYes : w.hospitalAskAll(free.length),
                  wide: true,
                  onPressed: busy || duty.asked ? null : () => attempt(ref.read(dutyProvider.notifier).ask),
                ),
              ],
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
