import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';
import 'ward.dart';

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

  /// The doctor says that somebody goes. The summary, the bill and the medicines are still to do. Nobody makes up [medicines] after a death.
  Future<void> add(String bed, String name, {bool medicines = true}) => change(
    (all) => all.any((l) => l.bed == bed)
        ? all
        : [
            ...all,
            Leaver(bed, name, 0, {
              HoldKind.summary: 'Dr. Meera Nair',
              HoldKind.bill: 'Imran Pathan',
              if (medicines) HoldKind.medicines: 'Tara Gupta',
            }),
          ],
  );

  /// One of the three is done.
  Future<void> clear(String bed, HoldKind kind) => change(
    (all) => all.withOne((l) => l.bed == bed, (l) => Leaver(l.bed, l.name, l.told, {...l.holds}..remove(kind))),
  );

  /// They have left. The bed is to be cleaned.
  Future<void> gone(String bed) async {
    await ref.read(wardProvider.notifier).left(bed);
    await change(
      (all) => [
        for (final l in all)
          if (l.bed != bed) l,
      ],
    );
  }
}
