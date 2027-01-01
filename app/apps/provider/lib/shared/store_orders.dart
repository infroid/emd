import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';
import 'store_items.dart';

/// The way of an order. [clash]: the bill of the supplier is not what we ordered or got.
enum OrderStage { asked, sent, here, matched, paid }

/// One thing in an order: how much we asked for, how much came, how much is on the bill, and both prices.
@immutable
class OrderLine {
  const OrderLine(this.name, this.ordered, this.price, {this.came, this.billed, this.asks, this.batch});
  final String name;
  final int ordered, price;
  final int? came, billed, asks;
  final String? batch;

  int get missing => came == null || billed == null ? 0 : billed! - came!;
  int get dearer => (asks ?? price) - price;
  bool get off => missing > 0 || dearer > 0;

  /// What we hold back: the pieces that did not come, and the price that nobody agreed to.
  int get held => missing * price + (came ?? 0) * dearer;

  OrderLine got(Goods g) => OrderLine(
    name,
    ordered,
    price,
    came: g.count,
    billed: billed,
    asks: asks,
    batch: g.batch.isEmpty ? null : g.batch,
  );
}

/// What was in the box: how many, "N44, Oct 2029" as it stands on it, and the day it ends. Null: it does not end.
typedef Goods = ({int count, String batch, Day? ends});

@immutable
class StoreOrder {
  const StoreOrder(this.id, this.from, this.day, this.stage, this.lines, {this.asked = false, this.refused = false});
  final String id, from, day;
  final OrderStage stage;
  final List<OrderLine> lines;

  /// [asked]: the supplier was asked to correct the bill. [refused]: the answer to a large order was no.
  final bool asked, refused;

  int get held => lines.fold(0, (a, l) => a + l.held);
  int get sum => lines.fold(0, (a, l) => a + l.ordered * l.price);
  bool get clash => stage == OrderStage.here && held > 0 && !asked;

  /// It waits for the yes of the manager or the owner.
  bool get waits => stage == OrderStage.asked && !refused;

  StoreOrder to({OrderStage? stage, List<OrderLine>? lines, bool? asked, bool? refused}) => StoreOrder(
    id,
    from,
    day,
    stage ?? this.stage,
    lines ?? this.lines,
    asked: asked ?? this.asked,
    refused: refused ?? this.refused,
  );
}

final ordersProvider = AsyncNotifierProvider<OrdersKeeper, List<StoreOrder>>(OrdersKeeper.new);

class OrdersKeeper extends SampleDesk<List<StoreOrder>> {
  @override
  List<StoreOrder> filled() => const [
    StoreOrder('1187', 'Kaveri Surgical', '9 Jun', OrderStage.here, [
      OrderLine('Gloves, nitrile M', 90, 310, came: 80, billed: 90, asks: 310, batch: 'N44, Oct 2029'),
      OrderLine('Cannula 20G', 180, 38, came: 180, billed: 180, asks: 41, batch: 'C09, Apr 2028'),
      OrderLine('Gauze roll', 200, 28, came: 200, billed: 200, asks: 28, batch: 'G31, Jan 2030'),
    ]),
    StoreOrder('1189', 'Sahya Traders', '10 Jun', OrderStage.sent, [
      OrderLine('IV set, adult', 400, 62),
      OrderLine('ECG paper', 10, 90),
    ]),
    StoreOrder('1190', 'Deccan Linen', '12 Jun', OrderStage.asked, [OrderLine('Bed sheet', 120, 240)]),
    StoreOrder('1181', 'Sahya Traders', '2 Jun', OrderStage.paid, [
      OrderLine('Saline 500 ml', 420, 24, came: 420, billed: 420),
    ]),
  ];
  @override
  List<StoreOrder> empty() => const [];

  /// Above this a yes comes first, in rupees.
  static const limit = 25000;

  /// One order for each supplier, on top of the list. [asks]: they wait for a yes. Answers with their numbers.
  Future<List<String>> send(Map<StoreItem, int> basket, String day, {required bool asks}) async {
    final all = await future, first = all.fold(1190, (a, o) => int.parse(o.id) > a ? int.parse(o.id) : a) + 1;
    final stage = asks ? OrderStage.asked : OrderStage.sent;
    final made = [
      for (final (n, from) in {for (final i in basket.keys) i.from}.indexed)
        StoreOrder('${first + n}', from, day, stage, [
          for (final MapEntry(key: i, value: many) in basket.entries)
            if (i.from == from) OrderLine(i.name, many, i.rupees),
        ]),
    ];
    await change((all) => [...made, ...all]);
    await ref.read(itemsProvider.notifier).ordered({
      for (final MapEntry(key: i, value: many) in basket.entries) i.id: many,
    }, asks: asks);
    return [for (final o in made) o.id];
  }

  /// The answer to orders that waited: they go out, or they stay here and never go.
  Future<void> answer(Set<String> ids, {required bool yes}) async {
    bool isIt(StoreOrder o) => o.waits && ids.contains(o.id);
    final names = {
      for (final o in await future)
        if (isIt(o)) ...[for (final l in o.lines) l.name],
    };
    await change((all) => all.withOne(isIt, (o) => yes ? o.to(stage: OrderStage.sent) : o.to(refused: true)));
    await ref.read(itemsProvider.future);
    await ref.read(itemsProvider.notifier).answered(names, yes: yes);
  }

  Future<void> _on(String id, StoreOrder Function(StoreOrder o) to) =>
      change((all) => all.withOne((o) => o.id == id, to));
  Future<void> credit(String id) => _on(id, (o) => o.to(asked: true));
  Future<void> receive(String id, Map<String, Goods> came) => _on(
    id,
    (o) => o.to(
      stage: OrderStage.here,
      lines: [for (final l in o.lines) l.got(came[l.name] ?? (count: 0, batch: '', ends: null))],
    ),
  );
}
