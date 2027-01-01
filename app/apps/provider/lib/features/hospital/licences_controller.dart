import 'package:emd_core/emd_core.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// A paper that the hospital may not work without. For a lawyer to confirm: which ones a hospital of this kind needs, and how early each has
/// to be asked for again.
@immutable
class Licence {
  const Licence(this.name, this.no, this.ends, {this.obj = Obj.licence, this.asked = false, this.paper});
  final String name, no;
  final Day ends;
  final Obj obj;

  /// The new one was asked for.
  final bool asked;

  /// The name of the file with a scan of it.
  final String? paper;

  int left(Day today) => ends.since(today);

  /// A new day is that of a new paper: the scan of the old one is not it.
  Licence copyWith({Day? ends, bool? asked}) =>
      Licence(name, no, ends ?? this.ends, obj: obj, asked: asked ?? this.asked, paper: ends == null ? paper : null);
}

final licencesProvider = AsyncNotifierProvider<LicencesKeeper, List<Licence>>(LicencesKeeper.new);

/// The one that ends first is on top.
class LicencesKeeper extends SampleDesk<List<Licence>> {
  static List<Licence> _sorted(Iterable<Licence> all) => [...all]..sort((a, b) => a.ends.since(b.ends));

  @override
  List<Licence> filled() => _sorted([
    Licence('Hospital registration', 'SAMPLE-101', Day(2027, 3, 31), obj: Obj.hospital),
    Licence('Fire safety', 'SAMPLE-102', Day(2026, 7, 4), obj: Obj.flag),
    Licence('Waste permit', 'SAMPLE-103', Day(2026, 12, 31), obj: Obj.bin),
    Licence('X-ray room', 'SAMPLE-104', Day(2028, 1, 15), obj: Obj.xray),
    Licence('Ultrasound room', 'SAMPLE-105', Day(2029, 5, 2), obj: Obj.scan),
    Licence('Pharmacy', 'SAMPLE-106', Day(2026, 8, 20), obj: Obj.pillbottle, asked: true),
    Licence('Lift', 'SAMPLE-107', Day(2027, 1, 10), obj: Obj.door),
  ]);
  @override
  List<Licence> empty() => const [];

  Future<void> asked(String name) =>
      change((all) => all.withOne((l) => l.name == name, (l) => l.copyWith(asked: true)));
  Future<void> renewed(String name, Day ends) =>
      change((all) => _sorted(all.withOne((l) => l.name == name, (l) => l.copyWith(ends: ends, asked: false))));
  Future<void> add(String name, String no, Day ends, {String? paper}) =>
      change((all) => _sorted([...all, Licence(name, no, ends, paper: paper)]));
}
