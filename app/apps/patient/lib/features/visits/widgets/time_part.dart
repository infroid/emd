import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../booking_controller.dart';
import '../visit_texts.dart';

/// The next days and the free times of the chosen one. A day that is full stays, struck out.
class TimePart extends StatelessWidget {
  const TimePart(this.week, {super.key, required this.pick, required this.onDay, required this.onTime});
  final List<FreeDay> week;
  final Pick pick;
  final ValueChanged<Day> onDay;
  final ValueChanged<DateTime> onTime;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(context.monthOf(pick.day.date)),
        EmdDays(
          label: w.visitsDays,
          days: [for (final day in week) _day(context, day)],
          chosen: pick.day.date,
          onChanged: onDay,
        ),
        const Gap(),
        EmdTimes(
          label: w.visitsTimes,
          times: [for (final t in pick.day.times) (value: t.startsAt, words: context.say.time(t.startsAt), off: false)],
          chosen: pick.time?.startsAt,
          onChanged: onTime,
          partOf: (at) => DayPart.of(at.minuteOfDay),
        ),
      ],
    );
  }

  DayItem<Day> _day(BuildContext context, FreeDay day) {
    final full = day.times.isEmpty, date = day.date, said = '${context.weekdayOf(date)} ${context.say.date(date)}';
    return DayItem(
      date,
      weekday: context.weekdayOf(date, short: true),
      date: '${date.day}',
      say: full ? context.words.visitsDayFull(said) : said,
      off: full,
    );
  }
}
