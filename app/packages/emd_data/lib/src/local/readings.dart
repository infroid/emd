import 'package:emd_core/emd_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../areas/person.dart';
import '../clock.dart';
import 'doses.dart' show nowProvider;
import 'phone.dart';
import 'plan.dart';
import 'samples/dose_samples.dart' show samplesProvider;
import 'samples/reading_samples.dart';

/// Every value of every measure. Stays on the phone unless the person shares a page with a doctor.
final readingsProvider = NotifierProvider<Readings, List<Reading>>(Readings.new);

class Readings extends Notifier<List<Reading>> {
  @override
  List<Reading> build() => ref.watch(samplesProvider) ? sampleReadings(ref.watch(clockProvider).now()) : const [];

  /// Adds a value. A total of the day and a night take the place of the last one from the same source, never of another one's. With
  /// [insteadOf] it takes the place of that one: an answer the person changed. Gives back how to undo it.
  void Function() add(
    Measure measure,
    num value, {
    num? low,
    Source source = Source.person,
    DateTime? at,
    Reading? insteadOf,
  }) {
    final now = at ?? ref.read(clockProvider).now();
    bool sameAgain(Reading r) =>
        measure.onceADay && r.measure == measure.id && r.source == source && r.at.indiaDay == now.indiaDay;
    final gone = [...state.where((r) => identical(r, insteadOf) || sameAgain(r))];
    final fresh = Reading(measure: measure.id, at: now, value: value, low: low, source: source);
    _swap(gone, [fresh]);
    return () => _swap([fresh], gone);
  }

  /// Takes back one that was wrong. What another source counted that day counts again. Gives back how to undo it.
  void Function() remove(Reading reading) {
    _swap([reading], const []);
    return () => _swap([reading], [reading]);
  }

  /// Only touches these, so what a watch sent in the meantime stays.
  void _swap(List<Reading> away, List<Reading> back) => state = [
    for (final r in state)
      if (!away.any((a) => identical(a, r))) r,
    ...back,
  ];
}

/// What the person is aiming for, by the id of the measure.
final targetsProvider = NotifierProvider<Targets, Map<String, Target>>(Targets.new);

class Targets extends Notifier<Map<String, Target>> {
  @override
  Map<String, Target> build() => ref.watch(samplesProvider) ? sampleTargets(ref.watch(clockProvider).now()) : const {};

  void set(String measure, Target target) => state = {...state, measure: target};
  void remove(String measure) => state = {...state}..remove(measure);
}

/// Whether the app may say by itself that a value is off its target. A lawyer has to answer first (medical device rules), so it is one
/// switch: `--dart-define=EMD_ALERTS=false` shows value and target side by side and says nothing more.
final alertsProvider = Provider<bool>((ref) => const bool.fromEnvironment('EMD_ALERTS', defaultValue: true));

/// Tracking is for adults: no trends, brief or reminders to measure for a child. Null: ask for the date of birth first. For a lawyer
/// to confirm.
final isAdultProvider = Provider.autoDispose<AsyncValue<bool?>>((ref) {
  final person = ref.watch(personProvider);
  // what is known stays known while the person is loaded again, also when that fails
  if (!person.hasValue) return person.whenData((_) => null);
  final born = person.requireValue.birthDate;
  return AsyncData(born == null ? null : ageOn(ref.watch(nowProvider).indiaDay, born) >= 18);
});

/// One measure as it stands now.
final measureProvider = Provider.autoDispose.family<MeasureNow, String>(
  (ref, id) => MeasureNow(
    measure: measureOf(id),
    readings: countedOf(measureOf(id), ref.watch(readingsProvider), ref.watch(sourceOrderProvider)),
    target: ref.watch(targetsProvider)[id],
    now: ref.watch(nowProvider),
    alerts: ref.watch(alertsProvider),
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

/// What needs a look in "Your health", the most urgent first, see [needLook]. Home lights up as long as there is one.
final needLookProvider = Provider.autoDispose<List<MeasureNow>>(
  (ref) => needLook([for (final topic in ref.watch(topicsProvider)) ...topic.measures]),
);
