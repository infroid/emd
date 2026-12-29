import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/duty.dart';
import '../../shared/role.dart';
import 'widgets/leave_sheet.dart';

/// When do I work? The seven days from today, a question of the manager with yes and no, and leave.
class StWeekScreen extends ConsumerStatefulWidget {
  const StWeekScreen({super.key});

  @override
  ConsumerState<StWeekScreen> createState() => _StWeekScreenState();
}

class _StWeekScreenState extends ConsumerState<StWeekScreen> with Busy {
  Future<void> _answer(DutyAsk ask, {required bool yes}) async {
    final w = context.words;
    if (await attempt(() => ref.read(dutyProvider.notifier).answer(ask, yes: yes)) && mounted) {
      context.toast(yes ? w.entrySaidYes : w.entrySaidNo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, me = seatOf(RoleScope.of(context)).person, today = context.say.now.indiaDay;
    return CarePage(
      w.entryWeek,
      value: ref.watch(dutyProvider),
      retry: () => ref.invalidate(dutyProvider),
      acts: [
        Act(w.entryLeave, EmdIcons.calendarPlus, () => context.sheet<void>((_) => LeaveSheet(me, first: today.add(1)))),
      ],
      panes: (context, duty) {
        final line = duty.roster.where((r) => r.person == me).firstOrNull ?? RosterLine(me, '', _five(today));
        final asked = duty.asks.where((a) => a.person == me && a.yes == null);
        return [
          Pane([
            const Center(child: EmdObject(Obj.roster, size: 88)),
            const Gap(),
            for (final a in asked) ...[
              EmdSlab.pad(
                children: [
                  Words.title(w.entryCanYou(context.say.date(today.add(a.day), weekday: true)), center: true),
                  Words(
                    '${a.ward}, ${context.say.clock(a.shift.from)} - ${context.say.clock(a.shift.to)}',
                    center: true,
                  ),
                  const Gap(),
                  EmdButtons([
                    EmdButton(w.yes, onPressed: busy ? null : () => _answer(a, yes: true)),
                    EmdButton.secondary(w.no, onPressed: busy ? null : () => _answer(a, yes: false)),
                  ]),
                ],
              ),
              const Gap(),
            ],
            EmdSlab(
              children: [
                for (final (i, s) in line.days.indexed)
                  EmdRow(
                    i == 0 ? w.today : context.say.date(today.add(i), weekday: true),
                    value: s == null
                        ? (line.leave.contains(i) ? w.entryOnLeave : w.entryDayOff)
                        : context.say.clock(s.from),
                    sub: s == null ? null : w.shiftName(s.name),
                    valueTone: s == null ? Tone.muted : Tone.plain,
                    onPressed: s == null
                        ? null
                        : () => context.sheet<void>((_) => LeaveSheet(me, first: today.add(i), swap: true)),
                  ),
              ],
            ),
            for (final l in duty.leaves.where((l) => l.person == me)) ...[
              const Gap(),
              EmdStateLine(
                w.entryAskedFor(context.say.date(l.first), l.yes == null ? 'open' : (l.yes! ? 'yes' : 'no')),
                icon: EmdIcons.clock,
                tone: switch (l.yes) {
                  null => Tone.muted,
                  true => Tone.act,
                  false => Tone.warn,
                },
              ),
            ],
          ]),
        ];
      },
    );
  }

  /// Not in the plan of the wards: the usual week, with a free Sunday.
  static List<Shift?> _five(Day today) => [
    for (var i = 0; i < 7; i++)
      DateTime.utc(today.year, today.month, today.day + i).weekday == DateTime.sunday ? null : Shift.morning,
  ];
}
