import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'records_controller.dart';

/// What a person wants to share: some records by id, or a whole category. Neither: the newest result.
typedef ShareWish = ({String ids, String? category});

/// What the server can share: every record of these kinds and days. It can be more than the person picked, so the page says it in full.
@immutable
class SharePlan {
  const SharePlan({
    required this.name,
    required this.kinds,
    required this.dates,
    required this.undated,
    required this.withMind,
    required this.doctors,
  });

  /// The first record, for the title.
  final String name;
  final List<RecordKind> kinds;
  final DateRange dates;

  /// None of them has a date. The server counts such a record as of today.
  final bool undated;

  /// Mental health notes fall under it that were not picked.
  final bool withMind;

  /// Three at most, the main doctor first.
  final List<DoctorRef> doctors;
}

/// Null: there is nothing to share.
final sharePlanProvider = FutureProvider.autoDispose.family<SharePlan?, ShareWish>((ref, wish) async {
  final doctors = await ref.watch(shareDoctorsProvider.future), records = await _picked(ref, wish);
  if (records.isEmpty) return null;
  final today = ref.read(nowProvider).indiaDay, kinds = {for (final r in records) r.kind}.toList();
  final days = [for (final r in records) dayShared(r, today)]..sort((a, b) => a.since(b));
  final dates = DateRange(from: days.first, to: days.last), ids = {for (final r in records) r.id};
  final mind = kinds.contains(RecordKind.healthDocument)
      ? await _all(ref, RecordCategoryId.mentalHealth)
      : const <HealthRecord>[];
  return SharePlan(
    name: records.first.title,
    kinds: kinds,
    dates: dates,
    undated: records.every((r) => r.date == null),
    withMind: mind.any((r) => !ids.contains(r.id) && kinds.contains(r.kind) && _within(dates, dayShared(r, today))),
    doctors: doctors.take(3).toList(),
  );
});

/// The day a record counts as when it is shared: its own, or today when it has none. Never a day to come.
Day dayShared(HealthRecord r, Day today) => r.date == null || r.date! > today ? today : r.date!;

bool _within(DateRange dates, Day day) => day.since(dates.from) >= 0 && day.since(dates.to) <= 0;

Future<List<HealthRecord>> _picked(Ref ref, ShareWish wish) async {
  if (wish.category case final id?) return _all(ref, RecordCategoryId.fromJson(id));
  if (wish.ids.isEmpty) return [?(await ref.watch(recordOverviewProvider.future)).newestResult];
  return Future.wait([for (final id in wish.ids.split(',')) ref.watch(recordProvider(id).future)]);
}

/// Every record of a category, page by page.
Future<List<HealthRecord>> _all(Ref ref, RecordCategoryId id) async {
  final provider = recordsProvider(newestOf(id));
  ref.listen(provider, (_, _) {});
  var page = await ref.read(provider.future);
  while (page.next != null) {
    await ref.read(provider.notifier).more();
    page = ref.read(provider).requireValue;
  }
  return page.items;
}
