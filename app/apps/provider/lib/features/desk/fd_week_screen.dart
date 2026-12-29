import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/queue.dart';
import 'week_controller.dart';
import 'widgets/book_sheet.dart';

/// Free times and bookings of any day in the next three months. One slot has one winner: the server decides, not two desks.
class FdWeekScreen extends ConsumerStatefulWidget {
  const FdWeekScreen({super.key});

  @override
  ConsumerState<FdWeekScreen> createState() => _FdWeekScreenState();
}

class _FdWeekScreenState extends ConsumerState<FdWeekScreen> {
  /// Days from today. [_first] is the one at the left of the strip.
  int _day = 0, _first = 0;
  String _line = 'A';

  Future<void> _other() async {
    final today = context.say.now.indiaDay, to = await context.askBookingDay(today.add(_day));
    if (to == null) return;
    setState(() {
      _day = to.since(today);
      _first = _day.clamp(0, WeekKeeper.days - 6);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, doctors = ref.watch(deskProvider).value?.doctors ?? const <DoctorLine>[];
    final person = ref.watch(bookingForProvider);
    return CarePage(
      w.deskWeek,
      root: true,
      value: ref.watch(weekProvider),
      retry: () => ref.invalidate(weekProvider),
      acts: [Act(w.deskOtherDay, EmdIcons.calendar3, _other)],
      panes: (context, week) {
        final slots = week.of(_day, _line);
        final booked = slots.where((s) => s.name != null), free = slots.where((s) => s.name == null);
        return [
          Pane([
            if (person != null) ...[
              EmdSlab(
                children: [
                  EmdRow(
                    person.name,
                    lead: EmdAvatar(initialsOf(person.name)),
                    sub: w.deskBookingFor,
                    end: EmdKey(
                      EmdIcons.xLg,
                      label: w.deskBookingForOther,
                      kind: KeyKind.flat,
                      onPressed: () => ref.read(bookingForProvider.notifier).take(null),
                    ),
                  ),
                ],
              ),
              const Gap(),
            ],
            EmdDays<int>(
              label: w.day,
              days: [
                for (var i = 0; i < (MediaQuery.sizeOf(context).width < 360 ? 5 : 6); i++)
                  _dayItem(context, _first + i, week),
              ],
              chosen: _day,
              onChanged: (i) => setState(() => _day = i),
            ),
            const Gap(),
            if (doctors.length > 1)
              EmdPills<String>(
                label: w.deskDoctor,
                slide: !context.wide,
                options: [for (final d in doctors) (d.id, d.short)],
                chosen: {_line},
                onChanged: (id) => setState(() => _line = id),
              ),
            EmdSection(w.deskFreeTimes),
            if (free.isEmpty)
              EmdEmpty(slots.isEmpty ? w.deskClosedThen : w.deskNoneFree, obj: Obj.calendar)
            else
              EmdTimes<int>(
                label: w.deskFreeTimes,
                times: [for (final s in free) (value: s.at, words: context.say.clock(s.at), off: false)],
                chosen: null,
                partOf: DayPart.of,
                onChanged: (at) => context.sheet<void>((_) => BookSheet(Slot(_day, _line, at))),
              ),
          ], flex: 3),
          Pane([
            EmdSection(w.deskBooked(booked.length), first: true),
            if (booked.isEmpty)
              EmdEmpty(w.deskNoneBooked, obj: Obj.people)
            else
              EmdSlab(
                children: [
                  for (final s in booked)
                    EmdRow(
                      s.name!,
                      lead: EmdAvatar(initialsOf(s.name!)),
                      value: context.say.clock(s.at),
                      onPressed: () => context.sheet<void>((_) => MoveSheet(slot: s)),
                    ),
                ],
              ),
          ], flex: 2),
        ];
      },
    );
  }

  DayItem<int> _dayItem(BuildContext context, int i, DeskWeek week) {
    final day = context.say.now.indiaDay.add(i), free = week.of(i, _line).where((s) => s.name == null).length;
    return DayItem(
      i,
      weekday: context.say.date(day, weekday: true).split(' ').first,
      date: '${day.day}',
      say: '${context.say.longDay(day.at(12 * 60))}, ${context.words.deskFreeCount(free)}',
      off: free == 0,
    );
  }
}
