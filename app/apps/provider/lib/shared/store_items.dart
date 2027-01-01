import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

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
    this.asked = 0,
    this.ends,
    this.obj = Obj.box,
  });
  final String id, name, unit, from, shelf;
  final int have, aDay, rupees;

  /// On the way from the supplier.
  final int coming;

  /// In an order that waits for a yes.
  final int asked;

  /// The first batch ends so soon that it goes out first: "18 Jul".
  final String? ends;
  final Obj obj;

  int get days => aDay == 0 ? 0 : have ~/ aDay;

  /// Under a week, and nothing was ordered yet: it goes into the basket by itself.
  bool get toBuy => days < 7 && coming == 0 && asked == 0;
  int get buys => ((aDay * 21 - have) / 10).ceil() * 10;

  StoreItem copyWith({int? have, int? coming, int? asked, String? ends}) => StoreItem(
    id,
    name,
    unit,
    have ?? this.have,
    aDay,
    from,
    rupees,
    shelf: shelf,
    coming: coming ?? this.coming,
    asked: asked ?? this.asked,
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

  /// What was ordered, by id, so that it is not ordered twice. [asks]: it waits for a yes, and nothing is on the way yet.
  Future<void> ordered(Map<String, int> many, {required bool asks}) => change(
    (all) => all.withOne(
      (i) => many.containsKey(i.id),
      (i) => asks ? i.copyWith(asked: many[i.id]) : i.copyWith(coming: many[i.id]),
    ),
  );

  /// The answer to an order that waited. After a no the things are in the basket again.
  Future<void> answered(Set<String> names, {required bool yes}) => change(
    (all) => all.withOne(
      (i) => i.asked > 0 && names.contains(i.name),
      (i) => i.copyWith(coming: yes ? i.asked : i.coming, asked: 0),
    ),
  );
}
