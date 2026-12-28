import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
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

class _Medicines extends ConsumerWidget {
  const _Medicines(this.ring, {required this.open});
  final Ring ring;
  final ValueChanged<String> open;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    ref.watch(medicinesProvider),
    onRetry: () => ref.invalidate(medicinesProvider),
    rows: ring.about.length,
    builder: (_, all) => EmdSlab(
      children: [
        for (final m in all.where((m) => ring.about.contains(m.id)))
          EmdRow(m.name, obj: medicineObj(m.form), sub: _times(context, m), onPressed: () => open(m.id)),
      ],
    ),
  );

  String _times(BuildContext context, Medicine m) => [
    for (final r in ring.all)
      if (r.about == m.id) context.say.clock(r.at),
  ].join(', ');
}
