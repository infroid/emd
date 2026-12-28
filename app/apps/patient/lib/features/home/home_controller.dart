import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The next visit with a time. Null: none is booked, or it could not be loaded. Home does not stop for that.
final nextVisitProvider = Provider.autoDispose<Visit?>((ref) {
  final booked = ref.watch(visitsProvider(VisitWhen.upcoming)).value?.items ?? const [];
  final timed = booked.where((v) => v.startsAt != null && v.kind != VisitKind.chat).toList()
    ..sort((a, b) => a.startsAt!.compareTo(b.startsAt!));
  return timed.firstOrNull;
});

/// Two readings for Home: first what is off its target, then the heart.
final homeReadingsProvider = Provider.autoDispose<List<MeasureNow>>((ref) {
  final all = [for (final topic in ref.watch(topicsProvider)) ...topic.measured]
      .where((m) => m.measure.scale != null && !m.measure.fromLab);
  final off = all.where((m) => m.off), heart = all.where((m) => !m.off && m.measure.topic == Topic.heart);
  return [...off, ...heart].take(2).toList();
});

/// Medicines in use that have to be ordered again. The phone counts what is left, so this news comes from here and not from the server.
final runningLowProvider = Provider.autoDispose<List<Medicine>>((ref) {
  final stocks = ref.watch(stockProvider), all = ref.watch(medicinesProvider).value ?? const [];
  return [
    for (final m in all)
      if (m.status == MedicineStatus.active && (stocks[m.id] ?? unknownStock).low) m,
  ];
});

/// What the person measured themselves in the last week, a list for each day, the newest first. Kept on the phone, so the server does not
/// list it.
final loggedLatelyProvider = Provider.autoDispose<List<List<Reading>>>((ref) {
  final since = ref.watch(nowProvider).subtract(const Duration(days: 7)), days = <Day, List<Reading>>{};
  final own = ref.watch(readingsProvider).where((r) => r.source == Source.person && r.at.isAfter(since)).toList()
    ..sort((a, b) => b.at.compareTo(a.at));
  for (final r in own) {
    days.putIfAbsent(r.at.indiaDay, () => []).add(r);
  }
  return days.values.toList();
});
