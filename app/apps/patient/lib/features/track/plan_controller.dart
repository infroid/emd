import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final planKeeper = Provider(PlanKeeper.new);

/// Switches a measure on or off, and its reminder with it: what is not tracked does not ring.
class PlanKeeper {
  PlanKeeper(this._ref);
  final Ref _ref;

  void track(Measure m, {required bool on}) {
    final item = _ref.read(planItemProvider(m.id)) ?? TrackItem(measure: m.id, byItself: _bySource(m));
    _ref.read(trackPlanProvider.notifier).set(item.copyWith(on: on));
    final reminder = _ref.read(planReminderProvider(m.id));
    if (reminder != null) _ref.read(remindersProvider.notifier).set(reminder.copyWith(on: on));
  }

  bool _bySource(Measure m) =>
      _ref.read(dataSourcesProvider).any((s) => _alone.contains(s.kind) && s.measures.contains(m.id));

  /// These count without anybody doing anything. A meter or a scale wants to be used.
  static const _alone = {Source.watch, Source.phone};
}

/// What the plan says about one measure. Null: it was never in it.
final planItemProvider = Provider.autoDispose.family<TrackItem?, String>(
  (ref, id) => ref.watch(trackPlanProvider).where((t) => t.measure == id).firstOrNull,
);

final planReminderProvider = Provider.autoDispose.family<Reminder?, String>(
  (ref, id) => ref.watch(remindersProvider).where((r) => r.kind == ReminderKind.measure && r.about == id).firstOrNull,
);

/// The plan in groups: what each doctor asked for, what the person chose, what the morning brief asks, what is counted by itself.
class PlanGroups {
  PlanGroups(List<TrackItem> plan) {
    for (final t in plan) {
      if (t.askedBy case final doctor?) {
        (byDoctor[doctor] ??= []).add(t);
      } else {
        (t.byItself
                ? alone
                : t.inBrief
                ? brief
                : own)
            .add(t);
      }
    }
  }
  final byDoctor = <String, List<TrackItem>>{};
  final own = <TrackItem>[], brief = <TrackItem>[], alone = <TrackItem>[];
}

final planGroupsProvider = Provider.autoDispose((ref) => PlanGroups(ref.watch(trackPlanProvider)));

/// Every measure whose name has these words in it, in either language.
List<Measure> findMeasures(String words) {
  final part = words.trim().toLowerCase();
  return [
    for (final m in catalogue)
      if (m.name.en.toLowerCase().contains(part) || m.name.hi.contains(part)) m,
  ];
}
