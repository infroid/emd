import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'desk_controller.dart';
import 'week_controller.dart';
import 'widgets/book_sheet.dart';

/// Free times and bookings of the coming days. One slot has one winner: the server decides, not two desks.
class FdWeekScreen extends ConsumerStatefulWidget {
  const FdWeekScreen({super.key});

  @override
  ConsumerState<FdWeekScreen> createState() => _FdWeekScreenState();
}

class _FdWeekScreenState extends ConsumerState<FdWeekScreen> with Busy {
  int _day = 0;
  String _line = 'A';

  @override
  Widget build(BuildContext context) {
    final w = context.words, doctors = ref.watch(deskProvider).value?.doctors ?? const [];
    return CarePage(
      w.deskWeek,
      root: true,
      value: ref.watch(weekProvider),
      retry: () => ref.invalidate(weekProvider),
      panes: (context, week) {
        final slots = week.of(_day, _line),
            booked = [
              for (final s in slots)
                if (s.name != null) s,
            ];
        final free = [
          for (final s in slots)
            if (s.name == null) s,
        ];
        return [
          Pane([
            EmdDays<int>(
              label: w.day,
              days: [
                for (var i = 0; i < (MediaQuery.sizeOf(context).width < 360 ? 5 : 6); i++) _dayItem(context, i, week),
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
              EmdEmpty(w.deskNoneFree, obj: Obj.calendar)
            else
              EmdTimes<int>(
                label: w.deskFreeTimes,
                times: [for (final s in free) (value: s.at, words: context.say.clock(s.at), off: false)],
                chosen: null,
                partOf: DayPart.of,
                onChanged: (at) => context.sheet<void>((_) => BookSheet(day: _day, line: _line, at: at)),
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
                      onPressed: () => context.sheet<void>((_) => MoveSheet(day: _day, slot: s)),
                    ),
                ],
              ),
          ], flex: 2),
        ];
      },
    );
  }

  DayItem<int> _dayItem(BuildContext context, int i, DeskWeek week) {
    final at = context.say.now.add(Duration(days: i)), free = week.of(i, _line).where((s) => s.name == null).length;
    final parts = context.say.date(Day(at.year, at.month, at.day), weekday: true).split(' ');
    return DayItem(
      i,
      weekday: parts.first,
      date: '${at.day}',
      say: '${context.say.longDay(at)}, ${context.words.deskFreeCount(free)}',
      off: free == 0,
    );
  }
}
