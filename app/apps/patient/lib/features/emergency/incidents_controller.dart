import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sos_controller.dart';

/// In the mock everything from before today is one of its samples, and what the person tries comes after them.
bool isSample(EmergencyRequest r) => usesMock && r.startedAt.isBefore(DemoClock.sampleNow);

/// The person's own requests, newest first. Every SOS that never got to the server is among them, also while the list cannot load.
final ownRequestsProvider = Provider.autoDispose<List<EmergencyRequest>>((ref) {
  final listed = ref.watch(emergencyRequestsProvider).value?.items ?? const [];
  return [...ref.watch(unsentSosProvider), ...listed.where((r) => !isSample(r))]
    ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
});

/// One of them, as it stands now.
final pastRequestProvider = Provider.autoDispose.family<AsyncValue<EmergencyRequest>, String>((ref, id) {
  final unsent = ref.watch(unsentSosProvider).where((r) => r.id == id).firstOrNull;
  return unsent == null ? ref.watch(emergencyRequestProvider(id)) : AsyncData(unsent);
});
