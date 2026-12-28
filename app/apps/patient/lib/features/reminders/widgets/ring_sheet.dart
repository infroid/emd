import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/may_notify.dart';
import '../reminders_controller.dart';
import '../reminders_screen.dart';

/// One time it rings: its time, and the page it is about. The time of a medicine is set with the medicine, so that dose and ring stay
/// together.
class RingSheet extends ConsumerWidget {
  const RingSheet(this.ring, {super.key});
  final Ring ring;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, reminders = ref.watch(remindersProvider);
    final now = reminders.where((r) => r.id == ring.first.id).firstOrNull ?? ring.first, about = now.about;
    void go(String id, [Map<String, String> params = const {}]) => context
      ..closeSheet<void>()
      ..open(id, params);

    return EmdSheet(
      title: context.nameOfRing(ring),
      foot: [
        if (ring.kind == ReminderKind.brief) EmdButton.secondary(w.remindersOpenBrief, onPressed: () => go('brief')),
        if (ring.kind == ReminderKind.weekly) EmdButton.secondary(w.remindersOpenWeek, onPressed: () => go('weekly')),
        if (ring.kind == ReminderKind.measure && about != null)
          EmdButton.secondary(
            w.remindersOpenMeasure,
            onPressed: () => go('trackTopic', {'id': measureOf(about).topic.name}),
          ),
        EmdButton.quiet(w.close, onPressed: context.closeSheet<void>),
      ],
      children: [
        if (ring.kind == ReminderKind.medicine)
          _Medicines(ring, open: (id) => go('rxDetail', {'id': id}))
        else
          EmdPicker(
            w.remindersTime,
            value: context.say.clock(now.at),
            icon: EmdIcons.clock,
            onPressed: () async {
              final at = await context.askTime(w.remindersTime, start: now.at);
              if (at != null) ref.read(reminderKeeper).move(now, at);
            },
          ),
      ],
    );
  }
}

/// Every dose that rings, in the order of the day, each with its switch.
class _Medicines extends ConsumerWidget {
  const _Medicines(this.ring, {required this.open});
  final Ring ring;
  final ValueChanged<String> open;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    ref.watch(medicinesProvider),
    onRetry: () => ref.invalidate(medicinesProvider),
    rows: ring.all.length,
    builder: (_, all) => EmdSlab(
      children: [
        for (final r in ring.all)
          if (all.where((m) => m.id == r.about).firstOrNull case final m?)
            RingSwitch(r, m.name, obj: medicineObj(m.form), onPressed: () => open(m.id)),
      ],
    ),
  );
}

/// One reminder: its name and time lead on, the switch beside it turns it on or off.
class RingSwitch extends ConsumerWidget {
  const RingSwitch(this.reminder, this.name, {super.key, required this.obj, required this.onPressed});
  final Reminder reminder;
  final String name;
  final Obj obj;
  final VoidCallback onPressed;

  Future<void> _turn(BuildContext context, WidgetRef ref, Reminder now, {required bool on}) async {
    if (on && !await mayNotify(context, ref)) return;
    ref.read(reminderKeeper).turn(now, on: on);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(remindersProvider).where((r) => r.id == reminder.id).firstOrNull ?? reminder;
    final time = context.say.clock(now.at);
    return Row(
      spacing: EmdSpace.s,
      children: [
        Expanded(
          child: EmdRow(name, obj: obj, sub: time, onPressed: onPressed),
        ),
        EmdSwitch(
          on: now.on,
          label: context.words.remindersSay(name, time),
          onChanged: (on) => unawaited(_turn(context, ref, now, on: on)),
        ),
      ],
    );
  }
}
