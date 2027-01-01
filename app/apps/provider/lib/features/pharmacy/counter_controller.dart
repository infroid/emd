import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/allergies.dart';
import '../../shared/money_book.dart';
import '../../shared/sample_desk.dart';
import 'bills_controller.dart';
import 'counter_model.dart';
import 'refills_controller.dart';
import 'register_controller.dart';
import 'stock_controller.dart';

export 'counter_model.dart';

final counterProvider = AsyncNotifierProvider<CounterKeeper, List<CounterVisit>>(CounterKeeper.new);

/// Everybody at the counter, each with what their record says of allergies. Without that answer there is no page: nobody may read a
/// record that could not be loaded as "not asked".
final atCounterProvider = Provider<AsyncValue<List<CounterVisit>>>((ref) {
  final visits = ref.watch(counterProvider), known = ref.watch(allergiesProvider);
  for (final part in [visits, known]) {
    if (part.hasError && !part.hasValue) return AsyncError(part.error!, part.stackTrace!);
  }
  if (!visits.hasValue || !known.hasValue) return const AsyncLoading();
  return AsyncData([for (final v in visits.requireValue) v.copyWith(allergies: known.requireValue.of(v.person))]);
});

extension ReloadCounter on WidgetRef {
  void reloadCounter() => this
    ..invalidate(counterProvider)
    ..invalidate(allergiesProvider);
}

class CounterKeeper extends SampleDesk<List<CounterVisit>> {
  @override
  List<CounterVisit> filled() => const [
    CounterVisit('A9', 'vikasp', 'Vikas Patil', 68, 'Dr. Neha Sheikh', [
      RxLine('Metformin 500 mg', '1-0-1', 60, 120, from: {'MT2207': 60}),
      RxLine('Telmisartan 40 mg', '1-0-0', 30, 210, from: {'TL4409': 15}),
      RxLine('Atorvastatin 10 mg', '0-0-1', 30, 95, atHome: true),
    ], waits: 6),
    CounterVisit('B5', 'leena', 'Leena Joseph', 41, 'Dr. Neha Sheikh', [
      RxLine('Pregabalin 75 mg', '0-0-1', 30, 340, h1: true, pack: 10),
      RxLine('Paracetamol 650 mg', '1-1-1', 15, 30),
    ], waits: 4),
    CounterVisit('C7', 'aarav', 'Aarav Rao', 7, 'Dr. Priya Joseph', [
      RxLine('Cetirizine syrup', '5 ml at night', 1, 60, pack: 1),
    ], waits: 1),
    CounterVisit('R3', 'rohit', 'Rohit Joshi', 61, 'Dr. Arjun Kulkarni', [
      RxLine('Ramipril 5 mg', '1-0-0', 30, 180, from: {'RM3120': 30}),
    ], refill: 'r3'),
  ];
  @override
  List<CounterVisit> empty() => const [];

  Future<void> _on(String token, CounterVisit Function(CounterVisit v) to) =>
      change((all) => all.withOne((v) => v.token == token, to));

  Future<void> line(String token, String name, RxLine Function(RxLine l) to) =>
      _on(token, (v) => v.copyWith(lines: v.lines.withOne((l) => l.name == name, to)));

  /// The next pack. An empty batch is followed by the one that ends after it. False: the shelf has no more of it.
  Future<bool> scan(String token, RxLine l) async {
    final item = (await ref.read(stockProvider.future)).where((s) => s.name == l.name).firstOrNull;
    final next = item?.next(days: l.days ?? 0, taken: l.from);
    if (next == null) return false;
    final here = next.have - (l.from[next.no] ?? 0), open = l.need - l.scanned;
    final now = [l.pack, here, open].reduce((a, b) => a < b ? a : b);
    await line(token, l.name, (l) => l.copyWith(from: {...l.from, next.no: (l.from[next.no] ?? 0) + now}));
    return true;
  }

  /// The bag goes over the counter: the shelf has less, the bill is written, the money is in the book, and the register has its line. It
  /// answers with the number of the bill. Null: everything was at home already.
  Future<String?> give(String token, PayWay way, {required String by}) async {
    final v = state.requireValue.firstWhere((v) => v.token == token), stock = await ref.read(stockProvider.future);
    await _on(token, (v) => v.copyWith(given: true));
    final given = v.lines.where((l) => !l.atHome);
    for (final l in given) {
      await ref.read(stockProvider.notifier).use(l.name, l.from);
    }
    await ref.read(registerProvider.future);
    await ref.read(registerProvider.notifier).write([
      for (final l in given)
        if (l.h1) (patient: v.name, medicine: l.name, count: l.scanned, doctor: v.doctor, address: v.address),
    ]);
    if (v.refill case final id?) await ref.read(refillsProvider.notifier).set(id, RefillState.given);
    if (given.isEmpty) return null;
    return ref
        .read(medicineBillsProvider.notifier)
        .add(
          v.name,
          [for (final l in given) ...stock.firstWhere((s) => s.name == l.name).billed(l.from, l.now)],
          way,
          by: by,
          what: 'Medicines',
          doctor: v.doctor,
        );
  }

  /// A prescription on paper from a doctor outside. [address]: of that doctor. It answers with its number at the counter.
  Future<String> paper(String name, int age, String doctor, List<RxLine> lines, {String address = ''}) async {
    final no = 'P${(await future).where((v) => v.paper).length + 1}';
    await change((all) => [...all, CounterVisit(no, no, name, age, doctor, lines, paper: true, address: address)]);
    return no;
  }

  /// What somebody asked for in the patient app is packed. It waits at the counter like every other bag, and is paid there.
  Future<void> pack(Refill r) async {
    final item = (await ref.read(stockProvider.future)).firstWhere((s) => s.name == r.medicine);
    await future;
    await change(
      (all) => [
        ...all,
        CounterVisit(r.token, r.person, r.name, r.age, r.doctor, [
          RxLine(
            r.medicine,
            r.times,
            r.asks,
            (item.price * r.asks).round(),
            from: item.take(r.asks, days: r.days),
            h1: item.h1,
          ),
        ], refill: r.id),
      ],
    );
    await ref.read(refillsProvider.notifier).set(r.id, RefillState.packed);
  }
}
