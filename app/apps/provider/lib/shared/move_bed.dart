import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bills.dart';
import 'calls.dart';
import 'chart.dart';
import 'doses.dart';
import 'leavers.dart';
import 'orders.dart';
import 'sample_desk.dart';
import 'stays.dart' as doctor show roundProvider;
import 'theatre.dart';
import 'vitals.dart';
import 'ward.dart';
import 'ward_tasks.dart';

/// Where something goes that is kept under a bed. Null: nowhere.
typedef _To = String? Function(String bed);

final bedThingsProvider = Provider(BedThings.new);

/// Everything that is kept by the number of a bed. It belongs to the patient: it goes along to another bed, and nobody who comes next gets any
/// of it. The real server keeps it by patient and does each of these steps in one call.
class BedThings {
  const BedThings(this._ref);
  final Ref _ref;

  Future<void> move(String from, String to) async {
    await _ref.read(wardProvider.future);
    await _ref.read(wardProvider.notifier).move(from, to);
    String? there(String bed) => bed == from
        ? to
        : bed == to
        ? null
        : bed;
    await Future.wait([
      ..._chart(there),
      _list(doctor.roundProvider, there, (s) => s.bed, (s, bed) => s.copyWith(bed: bed)),
      _list(staysProvider, there, (s) => s.bed, (s, bed) => s.copyWith(bed: bed)),
      _list(theatreProvider, there, (o) => o.bed, (o, bed) => o.copyWith(bed: bed)),
      _list(leaversProvider, there, (l) => l.bed, (l, bed) => Leaver(bed, l.name, l.told, l.holds)),
    ]);
  }

  /// They have left. The bed is to be cleaned. The bill and the operation stay: others still work with them.
  Future<void> left(String bed) async {
    await _ref.read(leaversProvider.notifier).gone(bed);
    String? nowhere(String b) => b == bed ? null : b;
    await Future.wait([
      ..._chart(nowhere),
      _list(doctor.roundProvider, nowhere, (s) => s.bed, (s, bed) => s.copyWith(bed: bed)),
    ]);
  }

  List<Future<void>> _chart(_To to) => [
    _list(wardOrdersProvider, to, (o) => o.bed, (o, bed) => o.copyWith(bed: bed)),
    _list(dosesProvider, to, (d) => d.bed, (d, bed) => d.inBed(bed)),
    _list(wardNotesProvider, to, (n) => n.bed, (n, bed) => WardNote(bed, n.text, n.by, n.at)),
    _list(fluidsProvider, to, (f) => f.bed, (f, bed) => Fluid(bed, f.kind, f.ml, f.at)),
    _list(tasksProvider, to, (t) => t.bed, (t, bed) => t.copyWith(bed: bed)),
    _list(callsProvider, to, (c) => c.id, (c, bed) => c.inBed(bed)),
    _map(vitalsProvider, to),
    _map(bedReportsProvider, to),
    _map(assessmentsProvider, to),
  ];

  Future<void> _list<N extends SampleDesk<List<E>>, E>(
    AsyncNotifierProvider<N, List<E>> kept,
    _To to,
    String Function(E) bedOf,
    E Function(E, String bed) put,
  ) async {
    await _ref.read(kept.future);
    await _ref
        .read(kept.notifier)
        .change(
          (all) => [
            for (final e in all)
              if (to(bedOf(e)) case final bed?) bed == bedOf(e) ? e : put(e, bed),
          ],
        );
  }

  Future<void> _map<N extends SampleDesk<Map<String, V>>, V>(
    AsyncNotifierProvider<N, Map<String, V>> kept,
    _To to,
  ) async {
    await _ref.read(kept.future);
    await _ref.read(kept.notifier).change((all) => {for (final MapEntry(:key, :value) in all.entries) ?to(key): value});
  }
}
