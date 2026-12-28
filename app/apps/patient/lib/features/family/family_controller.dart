import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One share of the list, for the page about it. Null: it has ended, or it never was.
final incomingShareProvider = Provider.autoDispose.family<AsyncValue<IncomingShare?>, String>((ref, id) {
  final now = ref.watch(nowProvider);
  return ref
      .watch(familyProvider)
      .whenData((family) => family.shares.where((s) => s.id == id && s.endsAt.isAfter(now)).firstOrNull);
});

/// "Meera" of "Meera Patel".
String firstName(String name) => name.split(' ').first;
