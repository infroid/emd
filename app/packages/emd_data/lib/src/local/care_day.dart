import 'dart:async';
import 'dart:convert';

import 'package:emd_api/emd_api.dart';
import 'package:emd_core/emd_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../areas/family.dart';
import '../areas/medicines.dart';
import '../net/api.dart';
import '../net/failure.dart';
import 'doses.dart';
import 'readings.dart';

/// What the phone knows of today and a carer can be shown. Everything else on this phone stays there.
const _fromPhone = {CareItem.doses, CareItem.missedDose, CareItem.lowStock, CareItem.readings};

/// A dose that is not marked an hour after it was due is worth asking about. For a clinician to confirm.
const missedAfter = Duration(hours: 1);

extension Marked on CareDose {
  /// Late and not marked. It can still have been taken, so nobody may read this as "take it now".
  // without "this" it would be the function of the same name in emd_core
  bool isMissed(DateTime now) => this.takenAt == null && at.add(missedAfter).isBefore(now);
}

/// The day of this person with everything that can be shown. It stays on the phone. [CareParts.only] makes what a carer gets of it. Null
/// while the medicines are not loaded.
final careDayProvider = Provider.autoDispose<CareDay?>((ref) {
  final all = ref.watch(medicinesProvider).value, day = ref.watch(doseDayProvider).value;
  if (all == null || day == null) return null;
  return CareDay(
    madeAt: day.now,
    doses: [for (final d in day.plan) CareDose(medicine: _nameOf(d.medicine), at: d.at, takenAt: day.takenOf(d)?.at)],
    lowStock: _low(all, ref.watch(stockProvider)),
    readings: _readings(ref.watch(readingsProvider)),
  );
});

extension CareParts on CareDay {
  /// Only what [items] allow. Whoever is told of a missed dose and nothing more gets the times, and not of which medicine.
  CareDay only(Iterable<CareItem> items) {
    final named = items.contains(CareItem.doses);
    return CareDay(
      madeAt: madeAt,
      doses: named
          ? doses
          : items.contains(CareItem.missedDose)
          ? [for (final d in doses ?? const <CareDose>[]) CareDose(at: d.at, takenAt: d.takenAt)]
          : null,
      lowStock: items.contains(CareItem.lowStock) ? lowStock : null,
      readings: items.contains(CareItem.readings) ? readings : null,
    );
  }
}

String _nameOf(Medicine m) => [m.name, ?m.strength].join(' ');

List<CareLowStock> _low(List<Medicine> all, Map<String, Stock> stocks) => [
  for (final m in all)
    if (m.status == MedicineStatus.active)
      if (stocks[m.id] ?? unknownStock case final stock when runsLow(m, stock))
        CareLowStock(medicine: _nameOf(m), left: stock.left!, unit: countUnitOf(m)),
];

/// The newest of the measures that people measure at home for a doctor, no older than a week.
List<CareReading> _readings(List<Reading> all) {
  final newest = <String, Reading>{};
  for (final r in all) {
    if (!const {'bp', 'glucose', 'glucoseAfter', 'weight', 'oxygen', 'temp'}.contains(r.measure)) continue;
    if (newest[r.measure]?.at.isAfter(r.at) ?? false) continue;
    newest[r.measure] = r;
  }
  return [for (final r in newest.values) CareReading(measure: r.measure, value: r.value, secondValue: r.low, at: r.at)];
}

/// Sends the day while a carer may see parts of it that only this phone knows: when something changed, and every quarter of an hour so
/// that nobody takes an old day for a quiet one. Without a carer it sends nothing at all. The app keeps it alive.
final careDaySenderProvider = Provider.autoDispose<void>((ref) {
  if (ref.watch(sessionProvider) == null) return;
  final carers = ref.watch(carersProvider).value ?? const [];
  final items = {
    for (final c in carers)
      if (c.state == CarerState.active) ...c.items.where(_fromPhone.contains),
  };
  if (items.isEmpty) return;
  String? sent;
  DateTime? sentAt;
  ref.listen(careDayProvider, fireImmediately: true, (_, all) {
    if (all == null) return;
    final day = all.only(items);
    final what = jsonEncode([day.doses, day.lowStock, day.readings]);
    if (what == sent && day.madeAt.difference(sentAt!) < const Duration(minutes: 15)) return;
    (sent, sentAt) = (what, day.madeAt);
    unawaited(
      ask(() => ref.read(apiProvider).family.sendCareDay(body: day)).then<void>(
        (_) {},
        // the next change or the next quarter of an hour tries again, and the carer sees how old the day is
        onError: (Object e) => e is Failure ? sent = null : throw e,
      ),
    );
  });
});
