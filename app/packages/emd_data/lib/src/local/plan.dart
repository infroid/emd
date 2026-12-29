import 'package:emd_core/emd_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock.dart';
import 'samples/dose_samples.dart' show samplesProvider;
import 'samples/plan_samples.dart';

/// What the person wants to track, or was asked to.
final trackPlanProvider = NotifierProvider<TrackPlan, List<TrackItem>>(TrackPlan.new);

class TrackPlan extends Notifier<List<TrackItem>> {
  @override
  List<TrackItem> build() => ref.watch(samplesProvider) ? samplePlan : const [];

  void set(TrackItem item) {
    final i = state.indexWhere((t) => t.measure == item.measure);
    state = i < 0 ? [...state, item] : ([...state]..[i] = item);
  }
}

/// Every reminder on this phone, in the order of the day.
final remindersProvider = NotifierProvider<Reminders, List<Reminder>>(Reminders.new);

class Reminders extends Notifier<List<Reminder>> {
  @override
  List<Reminder> build() => ref.watch(samplesProvider) ? sampleReminders : _ours;

  /// What the app offers by itself. The person can move them and switch them off.
  static const _ours = [
    Reminder(id: 'brief', kind: ReminderKind.brief, at: 420),
    Reminder(id: 'week', kind: ReminderKind.weekly, at: 1140, days: {7}, on: false),
  ];

  void set(Reminder reminder) => state = [
    for (final r in state)
      if (r.id != reminder.id) r,
    reminder,
  ]..sort((a, b) => a.at - b.at);

  void remove(String id) => state = [
    for (final r in state)
      if (r.id != id) r,
  ];

  /// When a medicine is deleted, its reminders go too.
  void forget(String about) => state = [
    for (final r in state)
      if (r.about != about) r,
  ];
}

final quietHoursProvider = NotifierProvider<QuietHoursKeeper, QuietHours>(QuietHoursKeeper.new);

class QuietHoursKeeper extends Notifier<QuietHours> {
  @override
  QuietHours build() => const QuietHours(from: 22 * 60, to: 7 * 60);
  void set(QuietHours hours) => state = hours;
}

/// Things to do that came out of advice, alerts and late check-ups.
final stepsProvider = NotifierProvider<Steps, List<Step>>(Steps.new);

class Steps extends Notifier<List<Step>> {
  @override
  List<Step> build() => ref.watch(samplesProvider) ? sampleSteps(ref.watch(clockProvider).now()) : const [];

  void add(Step step) => state = [...state, step];

  void setDone(String id, {required bool done}) => state = [
    for (final s in state)
      s.id == id
          ? Step(
              id: s.id,
              title: s.title,
              from: s.from,
              by: s.by,
              measure: s.measure,
              doneOn: done ? ref.read(clockProvider).now().indiaDay : null,
            )
          : s,
  ];
}
