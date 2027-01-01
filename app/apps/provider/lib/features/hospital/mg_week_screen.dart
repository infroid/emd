import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/duty.dart';
import '../../shared/patient_words.dart';

/// Who works when, for seven days. On a phone one day at a time, on a computer the whole week. One press changes a shift.
class MgWeekScreen extends ConsumerStatefulWidget {
  const MgWeekScreen({super.key});

  @override
  ConsumerState<MgWeekScreen> createState() => _MgWeekScreenState();
}

class _MgWeekScreenState extends ConsumerState<MgWeekScreen> with Busy {
  int _day = 0;

  String _of(RosterLine r, int day) {
    final w = context.words, s = r.days[day];
    return s != null ? w.hospitalShiftName(s.name) : (r.leave.contains(day) ? w.hospitalOnLeave : w.hospitalOff);
  }

  Future<void> _plan(RosterLine r, int day) async {
    final w = context.words, when = context.say.date(context.say.now.indiaDay.add(day), weekday: true);
    final what = await context.askOne(
      '${r.person}, $when',
      const ['morning', 'evening', 'night', 'off', 'leave'],
      say: (s) => switch (s) {
        'off' => w.hospitalOff,
        'leave' => w.hospitalOnLeave,
        _ => w.hospitalShiftName(s),
      },
      chosen: r.days[day]?.name ?? (r.leave.contains(day) ? 'leave' : 'off'),
    );
    if (what == null || !mounted) return;
    final shift = Shift.values.where((s) => s.name == what).firstOrNull;
    final rest = shift == null ? null : r.rest(day, shift);
    // For a lawyer to confirm: how much rest between two shifts the state asks for.
    if (rest != null && rest < RosterLine.enough) {
      final sure = await context.sure(w.hospitalRest(rest), sub: w.hospitalRestWhat, action: w.hospitalPlanAnyway);
      if (!sure || !mounted) return;
    }
    await attempt(() => ref.read(dutyProvider.notifier).plan(r.person, day, shift, leave: what == 'leave'));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, today = context.say.now.indiaDay;
    String short(int i) => i == 0 ? w.today : context.say.date(today.add(i));
    return CarePage(
      w.hospitalWeek,
      value: ref.watch(dutyProvider),
      retry: () => ref.invalidate(dutyProvider),
      acts: [Act(w.print, EmdIcons.printer, () => context.toast(w.printing))],
      panes: (context, duty) {
        if (duty.roster.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoWards, obj: Obj.roster)]),
          ];
        }
        return [
          Pane([
            EmdPills<int>(
              label: w.hospitalDay,
              options: [for (var i = 0; i < 7; i++) (i, short(i))],
              chosen: {_day},
              slide: true,
              onChanged: (i) => setState(() => _day = i),
            ),
            const Gap(),
            if (!context.wide) ...[const Center(child: EmdObject(Obj.roster, size: 72)), const Gap()],
            EmdTable<RosterLine>(
              rows: duty.roster,
              onOpen: (r) => _plan(r, _day),
              columns: [
                EmdCol(w.hospitalPerson, (r) => EmdCell(r.person, strong: true), flex: 2),
                EmdCol(w.hospitalWard, (r) => EmdCell(r.ward), from: 700),
                for (var i = 0; i < 7; i++)
                  EmdCol(
                    short(i),
                    (r) => EmdCell(_of(r, i), strong: i == _day, tone: r.days[i] == null ? Tone.muted : Tone.plain),
                  ),
              ],
              row: (r) => EmdRow(
                r.person,
                lead: PatientFace(r.person),
                sub: r.ward,
                value: _of(r, _day),
                valueTone: r.days[_day] == null ? Tone.muted : Tone.plain,
                onPressed: () => _plan(r, _day),
              ),
            ),
          ]),
        ];
      },
    );
  }
}
