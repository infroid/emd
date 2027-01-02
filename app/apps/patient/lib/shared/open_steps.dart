import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'measure_words.dart';
import 'visit_words.dart';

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

/// The check-up that a step is about, if it is one.
Measure? measureOfStep(Step s) => s.measure == null ? null : findMeasure(s.measure!);

extension StepWords on BuildContext {
  /// A check-up of our own list has a name in both languages, what a doctor wrote stays as it is.
  String stepName(Step s) {
    final m = measureOfStep(s);
    return s.from == null && m?.shape == Shape.event ? nameOf(m!) : s.title;
  }

  /// From whom, and by when: "Dr. Rao, 9 days late".
  String? stepWhen(Step s, Day today) {
    final parts = [
      if (s.from case final from?) shortName(from),
      if (s.lateOn(today)) _late(today.since(s.by!)) else if (s.by case final by?) words.trackBy(say.date(by)),
    ].join(', ');
    return parts.isEmpty ? null : parts[0].toUpperCase() + parts.substring(1);
  }

  String _late(int days) => days < 45 ? words.trackDaysLate(days) : words.trackMonthsLate((days / 30.4).round());
}
