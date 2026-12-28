import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// One ward in numbers.
typedef WardCount = ({String name, int taken, int free, int cleaning, int held});

/// What waits for a person: which page helps, and for how long it has waited.
enum NeedKind { bed, clean, insurer, nurse, machine, order }

typedef Need = ({NeedKind kind, String about, int? minutes});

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
      (name: 'ER', taken: 5, free: 0, cleaning: 1, held: 0),
    ],
    [
      (kind: NeedKind.bed, about: 'Suresh Yadav', minutes: 18),
      (kind: NeedKind.clean, about: '312', minutes: 47),
      (kind: NeedKind.nurse, about: 'ICU', minutes: null),
      (kind: NeedKind.machine, about: 'Autoclave 1', minutes: null),
      (kind: NeedKind.order, about: '₹56,900', minutes: 25),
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
}

/// The three things that hold a bed on the last day.
enum HoldKind { summary, bill, medicines }

@immutable
class Leaver {
  const Leaver(this.bed, this.name, this.told, this.holds);
  final String bed, name;

  /// Minutes since the family heard "home today".
  final int told;

  /// What is still open, and who has it.
  final Map<HoldKind, String> holds;
  int get clear => HoldKind.values.length - holds.length;
}

final leaversProvider = AsyncNotifierProvider<LeaversKeeper, List<Leaver>>(LeaversKeeper.new);

class LeaversKeeper extends SampleDesk<List<Leaver>> {
  @override
  List<Leaver> filled() => const [
    Leaver('318', 'Arun Tambe', 235, {HoldKind.summary: 'Dr. Arjun Kulkarni', HoldKind.bill: 'Insurer A'}),
    Leaver('317', 'Usha Gore', 160, {HoldKind.bill: 'PM-JAY'}),
    Leaver('309', 'Ganesh Bhosale', 95, {HoldKind.medicines: 'Tara Gupta'}),
    Leaver('304', 'Rekha Patil', 190, {}),
  ];
  @override
  List<Leaver> empty() => const [];

  Future<void> gone(String bed) => change(
    (all) => [
      for (final l in all)
        if (l.bed != bed) l,
    ],
  );
}
