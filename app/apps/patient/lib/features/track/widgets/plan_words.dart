import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../app/words.dart';

/// When something is measured, in a few words.
extension PlanWords on BuildContext {
  /// A day of the week, 1 is Monday: "Friday", with [letter] "F".
  String weekday(int day, {bool letter = false}) =>
      DateFormat(letter ? 'EEEEE' : 'EEEE', say.locale).format(DateTime.utc(2024, 1, day));

  /// How often: "Every day", "Fridays", "3 days a week", "Every morning", "Once a year". The days are those of the [reminder] where there
  /// is one, its time is on the page of the reminders. Null for what is off, counted by itself, or without a rhythm.
  String? rhythmOf(TrackItem item, Reminder? reminder) {
    final every = measureOf(item.measure).every, days = reminder?.days ?? item.days;
    return switch (item) {
      _ when !item.on || item.byItself => null,
      _ when item.inBrief => words.trackEveryMorning,
      _ when (reminder?.at ?? item.at) == null => switch (every?.inDays) {
        final days? when days >= 365 => words.trackYearly,
        final days? when days >= 28 => words.trackEveryMonths((days / 30.4).round()),
        _ => null,
      },
      _ => switch (days.length) {
        7 => words.trackEveryDay,
        1 => words.trackEveryOne(weekday(days.single)),
        _ => words.trackDaysAWeek(days.length),
      },
    };
  }
}
