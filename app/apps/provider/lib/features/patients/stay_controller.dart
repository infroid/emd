import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// Somebody who lies on a ward and belongs to this doctor.
@immutable
class Stay {
  const Stay(
    this.bed,
    this.name,
    this.age,
    this.sex,
    this.day,
    this.why, {
    this.news,
    this.watch = false,
    this.allergy,
    this.signs = const [],
    this.oxygen = const [],
    this.orders = const [],
    this.seen = false,
    this.leaving = false,
  });
  final String bed, name, sex, why;
  final int age, day;

  /// What changed since the last round.
  final String? news, allergy;

  /// Past a red line of the ward.
  final bool watch, seen;

  /// May go home today.
  final bool leaving;

  /// Name, value, and the range of the ward around it.
  final List<(String name, double value, String shown, double lo, double hi)> signs;
  final List<double> oxygen;
  final List<StayOrder> orders;

  Stay copyWith({bool? seen, List<StayOrder>? orders}) => Stay(
    bed,
    name,
    age,
    sex,
    day,
    why,
    news: news,
    watch: watch,
    allergy: allergy,
    signs: signs,
    oxygen: oxygen,
    orders: orders ?? this.orders,
    seen: seen ?? this.seen,
    leaving: leaving,
  );
}

/// Something the ward does because a doctor has signed it.
@immutable
class StayOrder {
  const StayOrder(this.what, this.how, {this.signed = true, this.stopped = false});
  final String what, how;
  final bool signed, stopped;
}

final staysProvider = AsyncNotifierProvider<StaysKeeper, List<Stay>>(StaysKeeper.new);

/// The lines, medicines and values are samples. Each hospital sets its own lines. For a clinician to confirm.
class StaysKeeper extends SampleDesk<List<Stay>> {
  @override
  List<Stay> filled() => const [
    Stay(
      '307',
      'Kavita Joshi',
      61,
      'female',
      3,
      'Chest infection',
      news: 'Oxygen 91% at 12:46 PM',
      watch: true,
      allergy: 'Sulfa',
      signs: [
        ('Oxygen', 91, '91%', 94, 100),
        ('Pulse', 112, '112', 60, 100),
        ('Breaths', 24, '24', 12, 20),
        ('Temperature', 38.4, '38.4 °C', 36, 37.5),
      ],
      oxygen: [95, 95, 94, 94, 93, 93, 92, 91],
      orders: [
        StayOrder('Ceftriaxone 1 g', 'Drip, once a day'),
        StayOrder('Azithromycin 500 mg', 'By mouth, once a day'),
        StayOrder('Oxygen 2 litres', 'Nose tube'),
        StayOrder('Amlodipine 5 mg', 'Held at 8 AM, BP was low', stopped: true),
      ],
    ),
    Stay(
      '310',
      'Lata Mane',
      47,
      'female',
      1,
      'Gall bladder surgery',
      news: 'Theatre at 2:30 PM',
      signs: [('Oxygen', 98, '98%', 94, 100), ('Pulse', 78, '78', 60, 100)],
      oxygen: [98, 98, 97, 98],
      orders: [StayOrder('Nothing by mouth', 'Since 6 AM')],
    ),
    Stay(
      '318',
      'Arun Tambe',
      58,
      'male',
      5,
      'Hip surgery',
      news: 'Walks with a frame',
      leaving: true,
      signs: [('Oxygen', 97, '97%', 94, 100), ('Pulse', 74, '74', 60, 100)],
      oxygen: [97, 97, 98, 97],
      orders: [StayOrder('Paracetamol 650 mg', 'By mouth, every 8 hours')],
    ),
    Stay(
      '324',
      'Bharat Lokhande',
      66,
      'male',
      8,
      'Diabetic foot',
      signs: [('Oxygen', 96, '96%', 94, 100), ('Pulse', 88, '88', 60, 100)],
      oxygen: [96, 95, 96, 96],
      orders: [StayOrder('Dressing', 'Every morning')],
    ),
  ];
  @override
  List<Stay> empty() => const [];

  Future<void> seen(String bed) => change((all) => all.withOne((s) => s.bed == bed, (s) => s.copyWith(seen: true)));

  /// Adds an order. It begins only when the doctor has signed it.
  Future<void> order(String bed, StayOrder order) =>
      change((all) => all.withOne((s) => s.bed == bed, (s) => s.copyWith(orders: [...s.orders, order])));

  Future<void> sign(String bed) => change(
    (all) => all.withOne(
      (s) => s.bed == bed,
      (s) => s.copyWith(orders: [for (final o in s.orders) StayOrder(o.what, o.how, stopped: o.stopped)]),
    ),
  );
}
