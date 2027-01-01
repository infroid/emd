import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'money_book.dart';
import 'sample_desk.dart';
import 'without_internet.dart';

enum PriceGroup {
  visits(Obj.stethoscope),
  care(Obj.bandage),
  tests(Obj.lab),
  beds(Obj.bed),
  theatre(Obj.surgeon),
  packages(Obj.box),
  papers(Obj.report);

  const PriceGroup(this.obj);
  final Obj obj;

  /// What a clinic without beds can sell.
  static const clinic = [visits, care, tests, papers];
}

@immutable
class Price {
  const Price(
    this.group,
    this.name,
    this.price, {
    this.obj,
    this.was,
    this.from,
    this.onPage = true,
    this.agreed = const {},
  });
  final PriceGroup group;
  final String name;
  final Obj? obj;

  /// In rupees. [was]: what a bill pays that was begun before [from].
  final int price;
  final int? was;
  final Day? from;

  /// Shown on the web page.
  final bool onPage;

  /// What an insurer pays for it, where that was agreed.
  final Map<String, int> agreed;

  Obj get picture => obj ?? group.obj;
  int on(Day day) => was != null && from != null && day < from! ? was! : price;
}

/// The one price list of a place. The desk, the bills, the set-up and the web page all read it.
final pricesProvider = AsyncNotifierProvider.family<PricesKeeper, List<Price>, Firm>(PricesKeeper.new);

/// The price of a first visit. Every other page asks here, so that it can never say two things.
extension FirstVisit on List<Price> {
  static const name = 'First visit', child = 'Child, first visit';
  int firstVisit({bool ofChild = false}) =>
      (where((p) => ofChild && p.name == child).firstOrNull ?? where((p) => p.name == name).firstOrNull)?.price ?? 0;
}

class PricesKeeper extends SampleDesk<List<Price>> with OnDevice {
  PricesKeeper(this.firm);
  final Firm firm;
  @override
  Object get copyOf => firm;

  @override
  List<Price> filled() => switch (firm) {
    Firm.own => const [
      Price(PriceGroup.visits, FirstVisit.name, 400),
      Price(PriceGroup.visits, 'Follow-up in 7 days', 0, obj: Obj.calendar),
      Price(PriceGroup.care, 'ECG', 300, obj: Obj.heartmonitor),
      Price(PriceGroup.care, 'Dressing', 150),
      Price(PriceGroup.papers, 'Fitness certificate', 200),
    ],
    Firm.clinic => const [
      Price(PriceGroup.visits, FirstVisit.name, 500),
      Price(PriceGroup.visits, 'Follow-up in 7 days', 0, obj: Obj.calendar),
      Price(PriceGroup.visits, FirstVisit.child, 600, obj: Obj.child),
      Price(PriceGroup.care, 'ECG', 300, obj: Obj.heartmonitor),
      Price(PriceGroup.care, 'Dressing', 150),
      Price(PriceGroup.care, 'Nebuliser', 120, obj: Obj.nebulizer),
      Price(PriceGroup.papers, 'Fitness certificate', 200),
    ],
    Firm.hospital => const [
      Price(PriceGroup.visits, FirstVisit.name, 600),
      Price(PriceGroup.visits, 'Emergency, first look', 900, obj: Obj.ambulance),
      Price(PriceGroup.tests, 'HbA1c', 450),
      Price(PriceGroup.tests, 'Chest X-ray', 500, obj: Obj.xray, agreed: {'Insurer A': 420}),
      Price(PriceGroup.care, 'ECG', 350, obj: Obj.heartmonitor, agreed: {'Insurer A': 300}),
      Price(PriceGroup.care, 'Dressing, small', 250),
      Price(PriceGroup.beds, 'General ward, a day', 1500, agreed: {'Insurer A': 1400, 'TPA C': 1350}),
      Price(PriceGroup.beds, 'Room for one, a day', 6000, agreed: {'Insurer A': 5200}),
      Price(PriceGroup.beds, 'ICU, a day', 9500, agreed: {'Insurer A': 8800, 'TPA C': 8500}),
      Price(PriceGroup.theatre, 'Theatre, an hour', 14000),
      Price(PriceGroup.packages, 'Cataract, one eye', 26000, agreed: {'PM-JAY': 18000}),
      Price(PriceGroup.packages, 'Birth, normal', 45000),
      Price(PriceGroup.papers, 'Copy of the file', 200),
    ],
  };
  @override
  List<Price> empty() => const [];

  /// [from]: bills that were begun before that day keep the old price.
  Future<void> set(String name, int price, {Day? from, bool? onPage, Map<String, int>? agreed}) => change(
    (all) => all.withOne(
      (p) => p.name == name,
      (p) => Price(
        p.group,
        p.name,
        price,
        obj: p.obj,
        was: price == p.price ? p.was : p.price,
        from: price == p.price ? p.from : from ?? ref.read(clockProvider).now().indiaDay,
        onPage: onPage ?? p.onPage,
        agreed: agreed ?? p.agreed,
      ),
    ),
  );

  Future<void> add(Price price) => change((all) => [...all, price]);

  /// Old bills keep their line.
  Future<void> remove(String name) => change(
    (all) => [
      for (final p in all)
        if (p.name != name) p,
    ],
  );
}
