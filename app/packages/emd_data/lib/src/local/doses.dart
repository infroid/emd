import 'package:emd_api/emd_api.dart';
import 'package:emd_core/emd_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../areas/medicines.dart';
import '../clock.dart';
import '../net/again.dart';
import 'samples/dose_samples.dart';

/// The time, once a minute. For whatever depends on "now", such as which dose is due.
final nowProvider = Provider.autoDispose<DateTime>((ref) {
  ref.again(const Duration(minutes: 1));
  return ref.watch(clockProvider).now();
});

/// Every dose the person logged, oldest first. Stays on the phone.
final takenDosesProvider = NotifierProvider<TakenDoses, List<TakenDose>>(TakenDoses.new);

class TakenDoses extends Notifier<List<TakenDose>> {
  @override
  List<TakenDose> build() => ref.watch(samplesProvider) ? sampleTaken(ref.watch(clockProvider).now()) : const [];

  void _add(TakenDose dose) => state = [...state, dose]..sort((a, b) => a.at.compareTo(b.at));
  void _remove(TakenDose dose) => state = [
    for (final d in state)
      if (!identical(d, dose)) d,
  ];

  /// After the times of a medicine changed today: [became] says which dose of the day is which one now, counted from 1. What was logged
  /// for a dose that is gone stays, as an extra one.
  void follow(String medicineId, Map<int, int> became, Day today) {
    final day = '$medicineId@${today.iso}#';
    state = [
      for (final d in state)
        if (d.planned?.startsWith(day) ?? false)
          TakenDose(
            medicineId: medicineId,
            at: d.at,
            used: d.used,
            planned: switch (became[int.parse(d.planned!.substring(day.length))]) {
              final nth? => '$day$nth',
              null => null,
            },
          )
        else
          d,
    ];
  }

  /// When a medicine is deleted, its doses go too.
  void forget(String medicineId) => state = [
    for (final d in state)
      if (d.medicineId != medicineId) d,
  ];
}

/// How many of each medicine are left, by its id. Stays on the phone.
final stockProvider = NotifierProvider<Stocks, Map<String, Stock>>(Stocks.new);

class Stocks extends Notifier<Map<String, Stock>> {
  @override
  Map<String, Stock> build() => ref.watch(samplesProvider) ? sampleStock : const {};

  void setLeft(String medicineId, num left) => _put(medicineId, Stock(left: left, alert: of(medicineId).alert));
  void setAlert(String medicineId, num at) => _put(medicineId, of(medicineId).withAlert(at));
  void forget(String medicineId) => state = {...state}..remove(medicineId);

  Stock of(String medicineId) => state[medicineId] ?? unknownStock;
  void _put(String id, Stock stock) => state = {...state, id: stock};
}

/// A medicine nobody counted yet.
const unknownStock = Stock();

/// The doses of today and what became of them.
final doseDayProvider = Provider.autoDispose<AsyncValue<DoseDay>>((ref) {
  final now = ref.watch(nowProvider), taken = ref.watch(takenDosesProvider);
  return ref
      .watch(medicinesProvider)
      .whenData((all) => DoseDay(now: now, plan: planFor(now.indiaDay, all), taken: taken));
});

final doseLog = Provider(DoseLog.new);

class DoseLog {
  DoseLog(this._ref);
  final Ref _ref;

  /// The dose that was logged last on this phone, whatever time the person gave it.
  TakenDose? get newest => _newest;
  TakenDose? _newest;

  /// Logs one dose and takes it off the count. Works without a connection. [planned] is the dose of the plan it was for. Left out, the
  /// rule in `emd_core` finds it. Answers how many are left, null if nobody counted them.
  num? log(Medicine medicine, DateTime at, {PlannedDose? planned}) {
    assert(canLogDose(medicine), 'A dose without an amount or a route is never logged.');
    final day = DoseDay(
      now: _ref.read(clockProvider).now(),
      plan: planFor(at.indiaDay, [medicine]),
      taken: _ref.read(takenDosesProvider),
    );
    final slot = planned ?? doseFor(medicine.id, at, day);
    final stocks = _ref.read(stockProvider.notifier), had = stocks.of(medicine.id);
    final left = had.after(packUnitsPerDose(medicine));
    final dose = _newest = TakenDose(
      medicineId: medicine.id,
      at: at,
      planned: slot?.id,
      used: (had.left ?? 0) - (left.left ?? 0),
    );
    _ref.read(takenDosesProvider.notifier)._add(dose);
    if (had.left != null) stocks._put(medicine.id, left);
    return left.left;
  }

  /// It was logged by mistake: the dose is gone, and what it took is back in the count.
  void takeBack(TakenDose dose) {
    if (!_ref.read(takenDosesProvider).contains(dose)) return;
    _ref.read(takenDosesProvider.notifier)._remove(dose);
    final stocks = _ref.read(stockProvider.notifier);
    if (stocks.of(dose.medicineId).left case final left?) stocks.setLeft(dose.medicineId, left + dose.used);
  }

  /// The last dose of this medicine today, or last night when it is just past midnight. Null: none.
  TakenDose? lately(String medicineId) {
    final now = _ref.read(clockProvider).now();
    return _ref
        .read(takenDosesProvider)
        .where((t) => t.medicineId == medicineId)
        .where((t) => t.at.indiaDay == now.indiaDay || now.difference(t.at) <= lastNight)
        .lastOrNull;
  }
}

/// How much of the plan was taken over the last full days, oldest first. Today is not in it, it is not over.
class DoseHistory {
  DoseHistory(Iterable<Medicine> medicines, Iterable<TakenDose> taken, Day today, {int days = 14})
    : days = [
        for (var i = days; i > 0; i--)
          _day(today.add(-i), medicines, {
            for (final t in taken)
              if (t.planned != null) t.planned!,
          }),
      ];
  final List<({Day day, int planned, int taken})> days;

  static ({Day day, int planned, int taken}) _day(Day day, Iterable<Medicine> medicines, Set<String> ids) {
    final plan = planFor(day, medicines);
    return (day: day, planned: plan.length, taken: plan.where((d) => ids.contains(d.id)).length);
  }

  int get planned => days.fold(0, (sum, d) => sum + d.planned);
  int get taken => days.fold(0, (sum, d) => sum + d.taken);

  /// The share of each day, 0 to 1. A day without a plan counts as done.
  List<double> get shares => [for (final d in days) d.planned == 0 ? 1 : d.taken / d.planned];
}

/// The last 14 full days of one medicine. Null for one without fixed times: there is nothing to count against.
final doseHistoryProvider = Provider.autoDispose.family<DoseHistory?, String>((ref, medicineId) {
  final all = ref.watch(medicinesProvider).value ?? const <Medicine>[];
  final one = all.where((m) => m.id == medicineId).toList();
  if (one.isEmpty || one.single.schedule?.times == null) return null;
  return DoseHistory(one, ref.watch(takenDosesProvider), ref.watch(nowProvider).indiaDay);
});

/// The last 14 full days of everything with fixed times.
final allDosesHistoryProvider = Provider.autoDispose<DoseHistory>(
  (ref) => DoseHistory(
    ref.watch(medicinesProvider).value ?? const [],
    ref.watch(takenDosesProvider),
    ref.watch(nowProvider).indiaDay,
  ),
);
