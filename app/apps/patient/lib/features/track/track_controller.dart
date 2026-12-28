import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The six that were always there, and sleep: shown with their number also when nothing is wrong with them.
const _everyday = ['bp', 'hr', 'glucose', 'weight', 'sleep', 'steps', 'temp'];

/// What "My health" shows with a number: one outside its target in front, then what else needs a look, then the everyday ones.
class Shelf {
  Shelf(List<TopicNow> topics, MeasureNow Function(String id) now) {
    final worst = [
      for (final t in _worstFirst(topics))
        if (t.look != Look.fine) t.worst!,
    ];
    hero = worst.where((m) => m.off).firstOrNull;
    rings = [
      ...worst.where((m) => m != hero),
      for (final m in _everyday.map(now))
        if (m.last != null && !worst.any((w) => w.measure.id == m.measure.id)) m,
    ];
    needLook = worst.length;
    isEmpty = topics.every((t) => t.measured.isEmpty);
  }

  /// The one to look at first. Null when nothing lies outside its target.
  late final MeasureNow? hero;
  late final List<MeasureNow> rings;

  /// How many topics have something to look at.
  late final int needLook;

  /// Nothing was ever measured.
  late final bool isEmpty;
}

final shelfProvider = Provider.autoDispose<Shelf>(
  (ref) => Shelf(ref.watch(topicsProvider), (id) => ref.watch(measureProvider(id))),
);

/// Keeps the order of the catalogue among equals.
List<TopicNow> _worstFirst(Iterable<TopicNow> all) => [
  for (final look in Look.values.reversed) ...all.where((t) => t.look == look),
];

/// The topics of "My health", those that need a look first. The cycle only shows when somebody tracks it.
final shownTopicsProvider = Provider.autoDispose<List<TopicNow>>((ref) {
  final all = _worstFirst(ref.watch(topicsProvider).where((t) => t.topic != Topic.cycle || _used(t)));
  final late = (ref.watch(lateDosesProvider) ?? 0) > 0;
  return late
      ? [...all.where((t) => t.topic == Topic.medicines), ...all.where((t) => t.topic != Topic.medicines)]
      : all;
});

bool _used(TopicNow t) => t.measures.any((m) => m.asked || m.last != null);

/// Doses of today that are late. Null: the medicines could not be loaded, so nobody knows.
final lateDosesProvider = Provider.autoDispose<int?>((ref) {
  final day = ref.watch(doseDayProvider).value;
  return day?.plan.where((d) => day.stateOf(d) == DoseState.overdue).length;
});

/// Things to do that are still open, the late ones first.
final openStepsProvider = Provider.autoDispose<List<Step>>((ref) {
  final today = ref.watch(nowProvider).indiaDay, open = ref.watch(stepsProvider).where((s) => !s.done);
  return [...open.where((s) => s.lateOn(today)), ...open.where((s) => !s.lateOn(today))];
});

/// The topic with this name, as an address spells it.
Topic? topicOf(String id) => Topic.values.asNameMap()[id];

/// The measure with this id. Null when an old link asks for one that does not exist.
Measure? findMeasure(String id) => catalogue.where((m) => m.id == id).firstOrNull;
