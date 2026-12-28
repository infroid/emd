import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../app/words.dart';

/// When something is measured, in a few words.
extension PlanWords on BuildContext {
  /// A day of the week, 1 is Monday: "Friday", with [short] "Fri", with [letter] "F".
  String weekday(int day, {bool short = false, bool letter = false}) =>
      DateFormat(letter ? 'EEEEE' : (short ? 'EEE' : 'EEEE'), say.locale).format(DateTime.utc(2024, 1, day));

  /// "Every day", "Every Friday", "Mon, Wed, Fri".
  String daysOf(Set<int> days) => switch (days.length) {
    7 => words.trackEveryDay,
    1 => words.trackEveryOne(weekday(days.single)),
    _ => [for (final d in days.toList()..sort()) weekday(d, short: true)].join(', '),
  };

  /// How often: "Every day, 7:30 AM", "In the morning brief", "Every 12 months". The time is that of the [reminder] where there is one.
  String rhythmOf(TrackItem item, Reminder? reminder) {
    final at = reminder?.at ?? item.at, every = measureOf(item.measure).every;
    return switch (item) {
      _ when !item.on => words.trackOff,
      _ when item.byItself => words.trackByItselfSub,
      _ when item.inBrief => words.trackInBrief,
      _ when at != null => '${daysOf(reminder?.days ?? item.days)}, ${say.clock(at)}',
      _ when every != null && every.inDays >= 365 => words.trackYearly,
      _ when every != null && every.inDays >= 28 => words.trackEveryMonths((every.inDays / 30.4).round()),
      _ => words.trackNoReminder,
    };
  }
}
