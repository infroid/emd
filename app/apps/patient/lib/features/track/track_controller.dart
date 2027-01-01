import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A topic of "Your health" and how it stands. [look] is null while nobody knows: the doses, when the medicines could not be loaded.
class TopicState {
  const TopicState(this.now, this.look);
  final TopicNow now;
  final Look? look;
  Topic get topic => now.topic;
  bool get toLookAt => look == Look.off || look == Look.old;
}

/// Every topic, those to look at first, the others in the order of the catalogue. The cycle only shows when somebody tracks it.
final topicStatesProvider = Provider.autoDispose<List<TopicState>>((ref) {
  final all = [
    for (final t in ref.watch(topicsProvider))
      if (t.topic != Topic.cycle || t.measures.any((m) => m.asked || m.last != null))
        TopicState(t, t.topic == Topic.medicines ? _dosesLook(ref.watch(doseDayProvider).value) : lookOf(t)),
  ];
  return [
    for (final look in const [Look.off, Look.old]) ...all.where((t) => t.look == look),
    ...all.where((t) => !t.toLookAt),
  ];
});

/// As its worst measure. A value without a target only counts when somebody asked for it, or when nothing in the topic has a target:
/// deep sleep that came along with the watch does not hide that the night was looked at. Nothing measured at all is [Look.never].
Look lookOf(TopicNow t) {
  if (t.look == Look.fine && t.measured.isEmpty) return Look.never;
  if (t.look != Look.plain) return t.look;
  final open = t.measured.any((m) => m.look == Look.plain && m.asked && m.measure.canHaveTarget);
  return !open && t.measured.any((m) => m.look == Look.fine) ? Look.fine : Look.plain;
}

Look? _dosesLook(DoseDay? day) => day == null
    ? null
    : day.plan.isEmpty
    ? Look.never
    : _late(day) > 0
    ? Look.off
    : Look.fine;

int _late(DoseDay day) => day.plan.where((d) => day.stateOf(d) == DoseState.overdue).length;

/// The measure in front of a topic: what is off its target, then what is old, then the most used. Null for check-ups and symptoms, which
/// stand side by side, and while there is no value.
MeasureNow? heroOf(TopicNow t) {
  if (const {Topic.checks, Topic.symptoms, Topic.cycle}.contains(t.topic)) return null;
  final all = t.measured.where((m) => m.measure.shape != Shape.event);
  return all.where((m) => m.look == Look.off).firstOrNull ??
      all.where((m) => m.look == Look.old).firstOrNull ??
      all.firstOrNull;
}

/// The last value of each topic that has nothing to look at, those that are old in front. Tests stand under their own key.
final latestProvider = Provider.autoDispose<List<MeasureNow>>((ref) {
  final look = {for (final m in ref.watch(needLookProvider)) m.measure.topic};
  final all = [
    for (final t in ref.watch(topicsProvider))
      if (t.topic != Topic.labs && !look.contains(t.topic)) ?heroOf(t),
  ];
  return [...all.where((m) => m.look == Look.old), ...all.where((m) => m.look != Look.old)];
});

/// The topic with this name, as an address spells it.
Topic? topicOf(String id) => Topic.values.asNameMap()[id];
