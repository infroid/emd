import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// Something the wards use up: how much is left, how fast it goes, and from whom it comes.
@immutable
class StoreItem {
  const StoreItem(
    this.id,
    this.name,
    this.unit,
    this.have,
    this.aDay,
    this.from,
    this.rupees, {
    required this.shelf,
    this.coming = 0,
    this.ends,
    this.obj = Obj.box,
  });
  final String id, name, unit, from, shelf;
  final int have, aDay, rupees;

  /// On the way from the supplier.
  final int coming;

  /// The first batch ends so soon that it goes out first: "18 Jul".
  final String? ends;
  final Obj obj;

  int get days => aDay == 0 ? 0 : have ~/ aDay;

  /// Under a week, and nothing on the way: it goes into the basket by itself.
  bool get toBuy => days < 7 && coming == 0;
  int get buys => ((aDay * 21 - have) / 10).ceil() * 10;

  StoreItem copyWith({int? have, int? coming, String? ends}) => StoreItem(
    id,
    name,
    unit,
    have ?? this.have,
    aDay,
    from,
    rupees,
    shelf: shelf,
    coming: coming ?? this.coming,
    ends: ends ?? this.ends,
    obj: obj,
  );
}

final itemsProvider = AsyncNotifierProvider<ItemsKeeper, List<StoreItem>>(ItemsKeeper.new);

class ItemsKeeper extends SampleDesk<List<StoreItem>> {
  static const _k = 'Kaveri Surgical', _s = 'Sahya Traders';

  @override
  List<StoreItem> filled() => const [
    StoreItem('gauze', 'Gauze roll', 'rolls', 45, 15, _k, 28, shelf: 'C2', obj: Obj.bandage),
    StoreItem('iv', 'IV set, adult', 'pieces', 96, 32, _s, 62, shelf: 'B1', coming: 400, obj: Obj.iv),
    StoreItem('cannula', 'Cannula 20G', 'pieces', 64, 16, _k, 38, shelf: 'B2', obj: Obj.injection),
    StoreItem('saline', 'Saline 500 ml', 'bags', 140, 28, _s, 24, shelf: 'A4', obj: Obj.iv),
    StoreItem('gloves', 'Gloves, nitrile M', 'boxes', 38, 6, _k, 310, shelf: 'C1', obj: Obj.gloves),
    StoreItem('syringe', 'Syringe 5 ml', 'pieces', 1900, 190, _s, 4, shelf: 'B3', obj: Obj.injection),
    StoreItem('ecg', 'ECG paper', 'rolls', 22, 1, _s, 90, shelf: 'D1', obj: Obj.heartmonitor),
    StoreItem('suture', 'Suture 3-0', 'pieces', 24, 1, _k, 140, shelf: 'D2', ends: '3 Aug', obj: Obj.suture),
  ];
  @override
  List<StoreItem> empty() => const [];

  Future<void> take(String id, int n) =>
      change((all) => all.withOne((i) => i.id == id, (i) => i.copyWith(have: i.have - n)));

  /// [count] came in. [ends]: "18 Jul", when it has to go out before the others.
  Future<void> arrived(String name, int count, {String? ends}) => change(
    (all) => all.withOne((i) => i.name == name, (i) => i.copyWith(have: i.have + count, coming: 0, ends: ends)),
  );

  Future<void> add(StoreItem item) => change((all) => [...all, item]);

  /// Everybody the store buys from.
  static List<String> suppliers(List<StoreItem> all) => {for (final i in all) i.from}.toList();

  /// The basket is sent, so the same thing is not ordered twice.
  Future<void> ordered() => change((all) => all.withOne((i) => i.toBuy, (i) => i.copyWith(coming: i.buys)));
}

/// What a ward asks the store for.
typedef StoreAsk = ({String id, String ward, String who, String at, bool urgent, List<(String, int)> lines, bool sent});

final asksProvider = AsyncNotifierProvider<AsksKeeper, List<StoreAsk>>(AsksKeeper.new);

class AsksKeeper extends SampleDesk<List<StoreAsk>> {
  @override
  List<StoreAsk> filled() => const [
    (
      id: 'a1',
      ward: 'ICU',
      who: 'Anil Thomas',
      at: '12:55 PM',
      urgent: true,
      lines: [('Cannula 20G', 10), ('IV set, adult', 12), ('Gloves, nitrile M', 4)],
      sent: false,
    ),
    (
      id: 'a2',
      ward: 'Ward 3',
      who: 'Reshma Pawar',
      at: '12:05 PM',
      urgent: false,
      lines: [('Gauze roll', 6), ('Syringe 5 ml', 100)],
      sent: false,
    ),
    (
      id: 'a3',
      ward: 'Theatre',
      who: 'Joel Mathew',
      at: '10:20 AM',
      urgent: false,
      lines: [('Suture 3-0', 8)],
      sent: true,
    ),
  ];
  @override
  List<StoreAsk> empty() => const [];

  Future<void> send(String id) => change(
    (all) => all.withOne(
      (a) => a.id == id,
      (a) => (id: a.id, ward: a.ward, who: a.who, at: a.at, urgent: a.urgent, lines: a.lines, sent: true),
    ),
  );
}
