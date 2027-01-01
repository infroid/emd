import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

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
    this.signs = const [],
    this.oxygen = const [],
    this.seen = false,
    this.leaving = false,
  });
  final String bed, name, sex, why;
  final int age, day;

  /// What changed since the last round.
  final String? news;

  /// Past a red line of the ward.
  final bool watch, seen;

  /// May go home today.
  final bool leaving;

  /// Name, value, and the range of the ward around it.
  final List<(String name, double value, String shown, double lo, double hi)> signs;
  final List<double> oxygen;

  Stay copyWith({String? bed, bool? seen, bool? leaving, String? news}) => Stay(
    bed ?? this.bed,
    name,
    age,
    sex,
    day,
    why,
    news: news ?? this.news,
    watch: watch,
    signs: signs,
    oxygen: oxygen,
    seen: seen ?? this.seen,
    leaving: leaving ?? this.leaving,
  );
}

/// The round of this doctor. The bill of a stay is in `bills.dart`.
final roundProvider = AsyncNotifierProvider<RoundKeeper, List<Stay>>(RoundKeeper.new);

/// The lines, medicines and values are samples. Each hospital sets its own lines. For a clinician to confirm.
class RoundKeeper extends SampleDesk<List<Stay>> {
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
      signs: [
        ('Oxygen', 91, '91%', 94, 100),
        ('Pulse', 112, '112', 60, 100),
        ('Breaths', 24, '24', 12, 20),
        ('Temperature', 38.4, '38.4 °C', 36, 37.5),
      ],
      oxygen: [95, 95, 94, 94, 93, 93, 92, 91],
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
    ),
  ];
  @override
  List<Stay> empty() => const [];

  Future<void> seen(String bed) => change((all) => all.withOne((s) => s.bed == bed, (s) => s.copyWith(seen: true)));

  /// Another bed: the patient stays on the round.
  Future<void> move(String from, String to) =>
      change((all) => all.withOne((s) => s.bed == from, (s) => s.copyWith(bed: to)));

  /// The doctor has signed the paper: this patient goes.
  Future<void> leaves(String bed, String news) =>
      change((all) => all.withOne((s) => s.bed == bed, (s) => s.copyWith(leaving: true, news: news)));
}
