import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The doses of a day in a ring: a piece for each, the same everywhere in the app.
extension DosePieces on DoseDay {
  RingPart partOf(PlannedDose d) => switch (stateOf(d)) {
    DoseState.taken => RingPart.done,
    DoseState.overdue => RingPart.late,
    DoseState.later => RingPart.todo,
  };

  /// The doses of one medicine.
  List<PlannedDose> of(String medicineId) => [...plan.where((d) => d.medicine.id == medicineId)];
}

/// The ring of one medicine: its doses today. Null when none is due by the clock, so an "as needed" medicine has no ring.
final todayRingProvider = Provider.autoDispose.family<RingPieces?, String>((ref, medicineId) {
  final day = ref.watch(doseDayProvider).value, doses = day?.of(medicineId) ?? const [];
  return doses.isEmpty ? null : RingPieces([for (final d in doses) day!.partOf(d)]);
});
