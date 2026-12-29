import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

@immutable
class Price {
  const Price(this.group, this.name, this.price, this.obj, {this.was});
  final Obj obj;

  /// `visits`, `care` or `papers`.
  final String group, name;

  /// In rupees. [was]: before today, for a bill that was begun under the old one.
  final int price;
  final int? was;
}

final pricesProvider = AsyncNotifierProvider<PricesKeeper, List<Price>>(PricesKeeper.new);

class PricesKeeper extends SampleDesk<List<Price>> {
  @override
  List<Price> filled() => const [
    Price('visits', 'First visit', 500, Obj.stethoscope),
    Price('visits', 'Follow-up in 7 days', 0, Obj.calendar),
    Price('visits', 'Child, first visit', 600, Obj.teddy),
    Price('care', 'ECG', 300, Obj.heartmonitor),
    Price('care', 'Dressing', 150, Obj.bandage),
    Price('care', 'Nebuliser', 120, Obj.nebulizer),
    Price('papers', 'Fitness certificate', 200, Obj.report),
  ];
  @override
  List<Price> empty() => const [];

  Future<void> set(String name, int price) =>
      change((all) => all.withOne((p) => p.name == name, (p) => Price(p.group, p.name, price, p.obj, was: p.price)));
}
