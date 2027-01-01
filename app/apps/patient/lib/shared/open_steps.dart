import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Things to do that are still open, the late ones first. A check-up that is late is one of them, also when nobody wrote it down.
final openStepsProvider = Provider.autoDispose<List<Step>>((ref) {
  final today = ref.watch(nowProvider).indiaDay, open = ref.watch(stepsProvider).where((s) => !s.done).toList();
  final all = [
    ...open,
    for (final m in catalogue.where((m) => m.topic == Topic.checks))
      if (ref.watch(measureProvider(m.id)) case final now when now.old && !open.any((s) => s.measure == m.id))
        Step(id: 'late-${m.id}', title: m.name.en, by: dueDay(now), measure: m.id),
  ];
  return [...all.where((s) => s.lateOn(today)), ...all.where((s) => !s.lateOn(today))];
});

/// The day something is expected again. Null without a value or a rhythm.
Day? dueDay(MeasureNow m) =>
    m.last == null || m.measure.every == null ? null : m.last!.at.indiaDay.add(m.measure.every!.inDays);
