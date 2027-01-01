import 'package:emd_api/emd_api.dart';

import 'doses.dart';

/// How much of a medicine is left at home. Counted on the phone only.
class Stock {
  const Stock({this.left, this.alert = usualAlert});

  /// In the unit of the pack: tablets, drops, doses, grams. Null: nobody counted it, so the app says so and promises no alert.
  final num? left;

  /// The person is told when it lasts this many days or fewer. Where the plan does not say how much a day takes, such as "as needed", it is
  /// this much or less of the pack.
  final num alert;

  Stock after(num used) => switch (left) {
    final left? => Stock(left: left > used ? left - used : 0, alert: alert),
    null => this,
  };
  Stock withAlert(num n) => Stock(left: left, alert: n);
}

/// A week: time for a pharmacy to bring it, and for a doctor to write a new prescription. For a clinician to confirm.
const usualAlert = 7;

/// What [m] takes out of its pack on a day of its plan. Null without a fixed plan or amount: then nobody can say how long it lasts.
num? usedPerDay(Medicine m) {
  final plan = m.schedule, minutes = plan?.intervalMinutes;
  final doses = plan?.times?.length ?? (minutes == null ? 0 : Duration.minutesPerDay / minutes);
  return doses > 0 && m.amountPerDose != null ? doses * packUnitsPerDose(m) : null;
}

/// How many days the count lasts. Null: not counted, or [usedPerDay] does not know. It only decides when to order. Whether a page may say
/// it is for that page: drops and liquids are never used to the last one.
num? daysLeft(Medicine m, Stock stock) {
  final left = stock.left, perDay = usedPerDay(m);
  return left == null || perDay == null ? null : left / perDay;
}

/// Time to order it again. What nobody counted is never low.
bool runsLow(Medicine m, Stock stock) => switch (daysLeft(m, stock) ?? stock.left) {
  final left? => left <= stock.alert,
  null => false,
};
