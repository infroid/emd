import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// All records of a category, the newest first.
RecordsQuery newestOf(RecordCategoryId id) => (category: id, sort: RecordSort.newest);

/// How many records a group holds. Null when a part of it is not counted, as the insurance and the contacts are not.
int? countOf(RecordGroup group) {
  if (group.categories.any((c) => c.count == null)) return null;
  return group.categories.fold<int>(0, (n, c) => n + c.count!);
}

/// The records of all groups, as far as they are counted.
int countAll(RecordOverview all) => all.groups.expand((g) => g.categories).fold<int>(0, (n, c) => n + (c.count ?? 0));

/// The newest record with a date of up to three categories of a group. What did not load is left out: the page does not stop for it.
final newestOfEachProvider = Provider.autoDispose.family<List<HealthRecord>, RecordGroupId>((ref, id) {
  final group = ref.watch(recordOverviewProvider).value?.groups.where((g) => g.id == id).firstOrNull;
  return [
    for (final c in group?.categories ?? const <RecordCategory>[])
      if ((c.count ?? 0) > 0)
        ?ref.watch(recordsProvider(newestOf(c.id))).value?.items.where((r) => r.date != null).firstOrNull,
  ].take(3).toList();
});

/// True while the linked hospitals and labs are asked for new records.
final syncProvider = NotifierProvider.autoDispose<SyncNotifier, bool>(SyncNotifier.new);

class SyncNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> run() async {
    if (state) return;
    state = true;
    try {
      await ref.read(recordsRepository).refresh();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

/// Whether some of the loaded records of a group came over ABHA.
final fromAbhaProvider = Provider.autoDispose.family<bool, RecordGroupId>((ref, id) {
  final group = ref.watch(recordOverviewProvider).value?.groups.where((g) => g.id == id).firstOrNull;
  return (group?.categories ?? const <RecordCategory>[])
      .where((c) => (c.count ?? 0) > 0)
      .expand((c) => ref.watch(recordsProvider(newestOf(c.id))).value?.items ?? const <HealthRecord>[])
      .any((r) => r.source == RecordSource.abha);
});

/// What counts as a vital sign here, as far as something was measured.
final vitalsProvider = Provider.autoDispose<List<MeasureNow>>(
  (ref) => [
    for (final id in const ['bp', 'hr', 'oxygen', 'glucose', 'weight', 'temp', 'steps'])
      if (ref.watch(measureProvider(id)) case final m when m.last != null) m,
  ],
);
