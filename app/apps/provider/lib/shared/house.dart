import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// One ward in numbers.
typedef WardCount = ({String name, int taken, int free, int cleaning, int held});

/// What waits for a person: which page helps, and for how long it has waited.
enum NeedKind { bed, clean, insurer, nurse, machine }

typedef Need = ({NeedKind kind, String about, int? minutes});

extension AboutSomebody on Need {
  /// Its words hold the name of a patient.
  bool get isPatient => kind == NeedKind.bed || kind == NeedKind.insurer;
}

@immutable
class House {
  const House(this.wards, this.needs, {this.leaving = 0});
  final List<WardCount> wards;
  final List<Need> needs;
  final int leaving;

  int get taken => wards.fold(0, (a, w) => a + w.taken);
  int get free => wards.fold(0, (a, w) => a + w.free);
  int get beds => wards.fold(0, (a, w) => a + w.taken + w.free + w.cleaning + w.held);
}

final houseProvider = AsyncNotifierProvider<HouseKeeper, House>(HouseKeeper.new);

class HouseKeeper extends SampleDesk<House> {
  @override
  House filled() => const House(
    [
      (name: 'General', taken: 25, free: 4, cleaning: 1, held: 2),
      (name: 'Ward 3', taken: 19, free: 2, cleaning: 2, held: 1),
      (name: 'Maternity', taken: 7, free: 2, cleaning: 0, held: 1),
      (name: 'ICU', taken: 7, free: 1, cleaning: 0, held: 0),
      (name: 'Emergency', taken: 5, free: 0, cleaning: 1, held: 0),
    ],
    [
      (kind: NeedKind.bed, about: 'Suresh Yadav', minutes: 18),
      (kind: NeedKind.clean, about: '312', minutes: 47),
      (kind: NeedKind.nurse, about: 'ICU', minutes: null),
      (kind: NeedKind.machine, about: 'Autoclave 1', minutes: null),
    ],
    leaving: 4,
  );
  @override
  House empty() => const House([], []);

  Future<void> done(NeedKind kind) => change(
    (h) => House(h.wards, [
      for (final n in h.needs)
        if (n.kind != kind) n,
    ], leaving: h.leaving),
  );

  /// New beds are free. A [ward] that is new comes last.
  Future<void> add(String ward, int beds) => change((h) {
    WardCount more(WardCount c) =>
        (name: c.name, taken: c.taken, free: c.free + beds, cleaning: c.cleaning, held: c.held);
    final wards = h.wards.any((c) => c.name == ward)
        ? h.wards.withOne((c) => c.name == ward, more)
        : [...h.wards, more((name: ward, taken: 0, free: 0, cleaning: 0, held: 0))];
    return House(wards, h.needs, leaving: h.leaving);
  });
}
