import 'package:emd_core/emd_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock.dart';
import 'doses.dart' show nowProvider;
import 'plan.dart';
import 'samples/dose_samples.dart' show usesSamples;
import 'samples/reading_samples.dart';

/// Every value of every measure. Stays on the phone unless the person shares a page with a doctor.
final readingsProvider = NotifierProvider<Readings, List<Reading>>(Readings.new);

class Readings extends Notifier<List<Reading>> {
  @override
  List<Reading> build() => usesSamples ? sampleReadings(ref.watch(clockProvider).now()) : const [];

  /// Adds a value. For a total of the day it takes the place of today's.
  void add(Measure measure, num value, {num? low, Source source = Source.person, DateTime? at}) {
    final now = at ?? ref.read(clockProvider).now();
    final again = measure.shape == Shape.dayTotal;
    state = [
      for (final r in state)
        if (!(again && r.measure == measure.id && r.at.indiaDay == now.indiaDay)) r,
      Reading(measure: measure.id, at: now, value: value, low: low, source: source),
    ];
  }
}

/// What the person is aiming for, by the id of the measure.
final targetsProvider = NotifierProvider<Targets, Map<String, Target>>(Targets.new);

class Targets extends Notifier<Map<String, Target>> {
  @override
  Map<String, Target> build() => usesSamples ? sampleTargets(ref.watch(clockProvider).now()) : const {};

  void set(String measure, Target target) => state = {...state, measure: target};
}

/// One measure as it stands now.
final measureProvider = Provider.autoDispose.family<MeasureNow, String>(
  (ref, id) => MeasureNow(
    measure: measureOf(id),
    readings: ref.watch(readingsProvider),
    target: ref.watch(targetsProvider)[id],
    now: ref.watch(nowProvider),
    asked: ref.watch(trackPlanProvider).any((t) => t.measure == id && t.on),
  ),
);

/// Every topic as it stands now, in the order of the catalogue. Medicines have no measure: see `doseDayProvider`.
final topicsProvider = Provider.autoDispose<List<TopicNow>>(
  (ref) => [
    for (final t in Topic.values)
      TopicNow(t, [
        for (final m in catalogue)
          if (m.topic == t) ref.watch(measureProvider(m.id)),
      ]),
  ],
);
