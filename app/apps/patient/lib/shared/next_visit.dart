import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The next visit with a time. Null: none is booked, or it could not be loaded. Home does not stop for that.
final nextVisitProvider = Provider.autoDispose<Visit?>((ref) {
  final booked = ref.watch(visitsProvider(VisitWhen.upcoming)).value?.items ?? const [];
  final timed = booked.where((v) => v.startsAt != null && v.kind != VisitKind.chat).toList()
    ..sort((a, b) => a.startsAt!.compareTo(b.startsAt!));
  return timed.firstOrNull;
});
