import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One share of the list, for the page about it. Null: it has ended, or it never was.
final incomingShareProvider = Provider.autoDispose.family<AsyncValue<IncomingShare?>, String>((ref, id) {
  final now = ref.watch(nowProvider);
  return ref
      .watch(familyProvider)
      .whenData((family) => family.shares.where((s) => s.id == id && s.endsAt.isAfter(now)).firstOrNull);
});

/// How much of the time from [start] to [end] is left, from 0 to 1.
double shareLeft(DateTime start, DateTime end, DateTime now) {
  final all = end.difference(start).inSeconds;
  return all <= 0 ? 0 : (end.difference(now).inSeconds / all).clamp(0, 1).toDouble();
}

/// "Meera" of "Meera Patel".
String firstName(String name) => name.split(' ').first;
