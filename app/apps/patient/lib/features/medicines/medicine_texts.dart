import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/words.dart';
import '../../shared/medicine_words.dart';

/// How a count, a dose and a schedule are written on these pages.
extension MedicineTexts on BuildContext {
  /// "9 mL", "18 tablets".
  String counted(Medicine m, num n) => amount(MedicineQuantity(amount: n, unit: countUnitOf(m)));

  /// "18" next to the picture can only be tablets, capsules or patches. Anything else is named: "9 mL", "1 dose".
  String countShort(Medicine m, num n) => switch (countUnitOf(m)) {
    MedicineUnit.tablet || MedicineUnit.capsule || MedicineUnit.patch => say.number(n, decimals: 2),
    _ => counted(m, n),
  };

  /// "Tablets" over a list of counts. A short unit stays as it is written: "mL".
  String unitTitle(MedicineUnit unit) =>
      words.medicineUnit(unit.name, 2).replaceFirstMapped(RegExp('^[a-z](?=[a-z])'), (m) => m[0]!.toUpperCase());

  /// "Not counted" without a count: the app never makes one up.
  String leftShort(Medicine m, num? left) => _left(left, (n) => countShort(m, n));
  String leftLong(Medicine m, num? left) => _left(left, (n) => counted(m, n));
  String _left(num? left, String Function(num n) write) => switch (left) {
    null => words.medicinesNotCounted,
    <= 0 => words.medicinesNoneLeft,
    final n => words.medicinesLeft(write(n)),
  };

  /// When the alert comes: "7 days before" where the plan says how long the count lasts, else "At 20 doses".
  String alertOf(Medicine m, Stock stock) => usedPerDay(m) == null
      ? words.medicinesAt(countShort(m, stock.alert))
      : words.medicinesDaysBefore(stock.alert.round());

  /// "1 tablet". Null when it was not recorded.
  String? doseOf(Medicine m) => m.amountPerDose == null ? null : amount(m.amountPerDose!);

  /// "Morning and night", "Every 6 hours", "As needed".
  String howOften(MedicineSchedule? s) => switch (s?.kind) {
    MedicineScheduleKind.timesOfDay => _listed([
      for (final part in {for (final t in s!.times!) DayPart.of(minutesOf(t.at))}) words.dayPart(part.name),
    ]),
    MedicineScheduleKind.interval => [
      every(s!.intervalMinutes!),
      if (s.keepOnMinutes case final on?) words.medicinesKeepOn(lasting(on)),
    ].join(', '),
    MedicineScheduleKind.asNeeded => words.medicinesAsNeeded,
    null => words.medicinesNoSchedule,
  };

  String every(int minutes) {
    if (minutes == 24 * 60) return words.medicinesOnceADay;
    return minutes % 60 == 0 ? words.medicinesEveryHours(minutes ~/ 60) : words.medicinesEveryMinutes(minutes);
  }

  /// "12 hours", "45 minutes".
  String lasting(int minutes) =>
      minutes % 60 == 0 ? words.medicinesHoursLong(minutes ~/ 60) : words.medicinesMinutesLong(minutes);

  /// "Morning, midday and night".
  String _listed(List<String> parts) {
    if (parts.length < 2) return parts.join();
    final small = [parts.first, ...parts.skip(1).map((p) => p.toLowerCase())];
    return words.medicinesAnd(small.take(parts.length - 1).join(', '), small.last);
  }

  /// "8 AM", "8:30 AM".
  String clockShort(int minute) => say.clock(minute).replaceFirst(':00', '');

  /// "7 days", or "Ongoing" without an end.
  String lengthOf(int? days) => days == null ? words.medicinesOngoing : words.medicinesDaysLong(days);

  String foodOf(FoodTiming food) => food == FoodTiming.anyTime ? words.medicinesAnyFood : words.medicineFood(food.name);

  /// The first letter of a weekday, and its name. 1 is Monday.
  String dayLetter(int weekday) => DateFormat('EEEEE', say.locale).format(DateTime.utc(2024, 1, weekday));
  String dayName(int weekday) => DateFormat('EEEE', say.locale).format(DateTime.utc(2024, 1, weekday));

  /// "weekdays", "Mon, Wed, Fri". Null for every day.
  String? daysOf(Set<int> days) {
    if (days.length == 7) return null;
    if (setEquals(days, weekdays)) return words.medicinesWeekdays;
    if (setEquals(days, weekend)) return words.medicinesWeekend;
    final short = DateFormat('EEE', say.locale);
    return [for (final d in days.toList()..sort()) short.format(DateTime.utc(2024, 1, d))].join(', ');
  }
}

/// How many a pack holds. Without a known pack it is 30, or more if there is more.
num wholeOf(Medicine m, num left) => m.pack?.amount ?? (left > 30 ? left : 30);
