import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';
import '../../shared/stock_fixes.dart';

/// What somebody found when the shelf was counted. [gap]: below zero when less was there than in the book.
typedef ShelfCount = ({int gap, String? why, String by});

@immutable
class Batch {
  const Batch(this.no, this.ends, this.months, this.have, {this.held = false, this.counted});
  final String no, ends;

  /// Until it expires.
  final int months, have;

  /// Taken off the shelf: expired or called back. It cannot be billed.
  final bool held;

  /// The last count. Null: nobody has counted it yet.
  final ShelfCount? counted;

  Batch copyWith({int? have, bool? held, ShelfCount? counted}) =>
      Batch(no, ends, months, have ?? this.have, held: held ?? this.held, counted: counted ?? this.counted);
}

@immutable
class StockItem {
  const StockItem(
    this.id,
    this.name,
    this.aDay,
    this.batches, {
    this.shelf = 'B3',
    this.ordered = 0,
    this.obj = Obj.tablet,
    this.price = 0,
    this.free = false,
    this.h1 = false,
  });
  final String id, name, shelf;
  final Obj obj;

  /// Sold on a usual day.
  final double aDay;
  final List<Batch> batches;
  final int ordered;

  /// In rupees for one: a tablet, a sachet, a pen.
  final double price;

  /// May be sold without a prescription. For a lawyer and a pharmacist to confirm: which medicines are on this list.
  final bool free;

  /// It goes into the H1 register.
  final bool h1;

  /// What is given next: the batch that ends first, but not before the course of [days] is over. [taken] has left the shelf already.
  Batch? next({int days = 0, Map<String, int> taken = const {}}) => ([
    for (final b in batches)
      if (!b.held && b.have > (taken[b.no] ?? 0) && b.months * 30 >= days && b.months > 0) b,
  ]..sort((a, b) => a.months.compareTo(b.months))).firstOrNull;

  /// [count] more, on top of [taken]: out of one batch until it is empty, then out of the next one. It holds less when the shelf does.
  Map<String, int> take(int count, {int days = 0, Map<String, int> taken = const {}}) {
    final from = {...taken};
    for (var left = count; left > 0;) {
      final b = next(days: days, taken: from);
      if (b == null) break;
      final now = (b.have - (from[b.no] ?? 0)).clamp(0, left);
      from[b.no] = (from[b.no] ?? 0) + now;
      left -= now;
    }
    return from;
  }

  int get have => batches.where((b) => !b.held).fold(0, (a, b) => a + b.have);
  int get days => aDay == 0 ? 999 : (have / aDay).floor();
  bool get low => days < 7;

  /// A batch that ends before it can be sold.
  bool get ending => batches.any((b) => !b.held && b.months <= 2);

  StockItem copyWith({List<Batch>? batches, int? ordered}) => StockItem(
    id,
    name,
    aDay,
    batches ?? this.batches,
    shelf: shelf,
    ordered: ordered ?? this.ordered,
    obj: obj,
    price: price,
    free: free,
    h1: h1,
  );
}

final stockProvider = AsyncNotifierProvider<StockKeeper, List<StockItem>>(StockKeeper.new);

class StockKeeper extends SampleDesk<List<StockItem>> {
  @override
  List<StockItem> filled() => const [
    StockItem('ors', 'ORS sachets', 14, [], shelf: 'A1', obj: Obj.water, price: 22, free: true),
    StockItem('metformin', 'Metformin 500 mg', 60, [Batch('MT2207', 'Nov 2027', 17, 240)], price: 2),
    StockItem('telmisartan', 'Telmisartan 40 mg', 15, [
      Batch('TL4102', 'Jun 2026', 0, 15),
      Batch('TL4409', 'Aug 2026', 2, 15),
      Batch('TL5120', 'Feb 2028', 20, 60),
    ], price: 7),
    StockItem('pantoprazole', 'Pantoprazole 40 mg', 1, [Batch('PN3307', 'Jul 2026', 1, 45)], shelf: 'B1', price: 9),
    StockItem(
      'insulin',
      'Insulin glargine pen',
      .1,
      [Batch('IG7745', 'Aug 2026', 2, 6)],
      shelf: 'Fridge',
      obj: Obj.injection,
      price: 640,
    ),
    StockItem('amlodipine', 'Amlodipine 5 mg', 4, [Batch('AM1190', 'Jul 2027', 13, 120)], price: 3),
    StockItem(
      'paracetamol',
      'Paracetamol 650 mg',
      22,
      [Batch('PC8841', 'Mar 2028', 21, 900)],
      shelf: 'A2',
      price: 2,
      free: true,
    ),
    StockItem(
      'pregabalin',
      'Pregabalin 75 mg',
      3,
      [Batch('PG2214', 'Jan 2028', 19, 90)],
      shelf: 'Locked',
      price: 11.3,
      h1: true,
    ),
    StockItem('cefixime', 'Cefixime 200 mg', 2, [Batch('CX0931', 'Oct 2027', 16, 60)], price: 12, h1: true),
    StockItem(
      'bandage',
      'Crepe bandage',
      1,
      [Batch('BD110', 'Dec 2029', 42, 24)],
      shelf: 'C1',
      obj: Obj.bandage,
      price: 85,
      free: true,
    ),
    StockItem(
      'saline',
      'Saline nose drops',
      1,
      [Batch('SN402', 'Sep 2027', 15, 18)],
      shelf: 'C2',
      obj: Obj.syrup,
      price: 60,
      free: true,
    ),
    StockItem(
      'cetirizine',
      'Cetirizine syrup',
      .5,
      [Batch('CT0118', 'Mar 2027', 9, 12)],
      shelf: 'C2',
      obj: Obj.syrup,
      price: 60,
    ),
    StockItem('ramipril', 'Ramipril 5 mg', 3, [Batch('RM3120', 'Dec 2027', 18, 90)], price: 6),
    StockItem('azithromycin', 'Azithromycin 500 mg', 2, [Batch('AZ0457', 'May 2027', 11, 30)], price: 24),
    StockItem(
      'salbutamol',
      'Salbutamol nebules',
      6,
      [Batch('SB1201', 'Aug 2026', 2, 4), Batch('SB1377', 'Nov 2027', 17, 60)],
      shelf: 'B2',
      obj: Obj.nebulizer,
      price: 12,
    ),
    StockItem(
      'noradrenaline',
      'Noradrenaline',
      4,
      [Batch('NA0902', 'Jan 2027', 7, 40)],
      shelf: 'Fridge',
      obj: Obj.injection,
      price: 48,
    ),
    StockItem(
      'midazolam',
      'Midazolam',
      2,
      [Batch('MZ0611', 'Sep 2027', 15, 25)],
      shelf: 'Locked',
      obj: Obj.injection,
      price: 32,
      h1: true,
    ),
    StockItem(
      'drip',
      'Saline 500 ml',
      20,
      [Batch('NS8120', 'Feb 2028', 20, 180)],
      shelf: 'D1',
      obj: Obj.water,
      price: 28,
    ),
  ];
  @override
  List<StockItem> empty() => const [];

  /// With every correction that the owner has allowed, those of today and the next ones.
  @override
  Future<List<StockItem>> build() async {
    ref.listen(stockFixesProvider, (before, now) {
      if (state.value case final all?) state = AsyncData(now.skip(before?.length ?? 0).fold(all, _fixed));
    });
    final all = await super.build();
    return ref.read(stockFixesProvider).fold<List<StockItem>>(all, _fixed);
  }

  /// It comes off the batch that is given next, as at the counter.
  static List<StockItem> _fixed(List<StockItem> all, StockFix fix) => all.withOne((s) => s.name == fix.name, (s) {
    final from = s.next();
    return from == null
        ? s
        : s.copyWith(
            batches: s.batches.withOne(
              (b) => b == from,
              (b) => Batch(b.no, b.ends, b.months, b.have + fix.count < 0 ? 0 : b.have + fix.count),
            ),
          );
  });

  Future<void> order(Iterable<String> ids) =>
      change((all) => all.withOne((s) => ids.contains(s.id), (s) => s.copyWith(ordered: (s.aDay * 30).ceil())));

  /// What left the shelf, batch by batch.
  Future<void> use(String name, Map<String, int> from) => change(
    (all) => all.withOne(
      (s) => s.name == name,
      (s) => s.copyWith(
        batches: [for (final b in s.batches) b.copyWith(have: (b.have - (from[b.no] ?? 0)).clamp(0, b.have))],
      ),
    ),
  );

  Future<void> hold(String id, String batch) => _on(id, batch, (b) => b.copyWith(held: true));

  /// The book follows the shelf: [have] is there. Why it differs stays with the batch, and who counted.
  Future<void> counted(String id, String batch, int have, {required String by, String? why}) =>
      _on(id, batch, (b) => b.copyWith(have: have, counted: (gap: have - b.have, why: why, by: by)));

  Future<void> _on(String id, String batch, Batch Function(Batch b) to) => change(
    (all) => all.withOne((s) => s.id == id, (s) => s.copyWith(batches: s.batches.withOne((b) => b.no == batch, to))),
  );
}
