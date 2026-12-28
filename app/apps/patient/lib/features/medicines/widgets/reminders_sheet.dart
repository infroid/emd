import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../medicine_texts.dart';
import '../medicines_controller.dart';
import 'reminder_sheet.dart';

/// The name of a reminder: the person's own, or the part of the day it rings in.
String reminderName(BuildContext context, Reminder r) => r.label ?? context.words.dayPart(DayPart.of(r.at).name);

/// When this phone rings for a medicine: each on or off at once, a time to change, a time to add.
class RemindersSheet extends ConsumerWidget {
  const RemindersSheet(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(medicineRemindersProvider(id));
    return EmdSheet(
      title: w.medicinesReminders,
      sub: all.isEmpty ? w.medicinesNoReminders : null,
      foot: [
        EmdButton(w.medicinesDone, onPressed: context.closeSheet<void>),
        EmdButton.quiet(
          w.medicinesAllReminders,
          onPressed: () {
            context.closeSheet<void>();
            context.open('reminders');
          },
        ),
      ],
      children: [
        if (all.isNotEmpty) EmdSlab(children: [for (final r in all) _ReminderLine(r, key: ValueKey(r.id))]),
        const Gap.s(),
        EmdButton.quiet(
          w.medicinesAddTime,
          icon: EmdIcons.plusLg,
          onPressed: () => askReminder(context, newReminderFor(id, w.medicinesReminder)),
        ),
      ],
    );
  }
}

class _ReminderLine extends ConsumerWidget {
  const _ReminderLine(this.reminder, {super.key});
  final Reminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = reminder, name = reminderName(context, r);
    return Row(
      spacing: EmdSpace.s,
      children: [
        Expanded(
          child: EmdRow(
            name,
            sub: [context.say.clock(r.at), if (r.on) ?context.daysOf(r.days)].join(', '),
            obj: DayPart.of(r.at).obj,
            onPressed: () => askReminder(context, r),
          ),
        ),
        EmdSwitch(
          on: r.on,
          label: context.words.medicinesSayReminder(name),
          onChanged: (on) =>
              unawaited(turnReminder(context, ref, r.copyWith(on: on, days: r.days.isEmpty ? everyDay : null))),
        ),
      ],
    );
  }
}

/// Keeps [r]. One that is on needs the phone to allow notifications: without that it stays off, and the person hears why.
Future<void> turnReminder(BuildContext context, WidgetRef ref, Reminder r) async {
  final w = context.words, tools = ref.read(phoneToolsProvider), all = ref.read(remindersProvider.notifier);
  if (!r.on || await ref.read(medicineActions).mayRing()) return all.set(r);
  all.set(r.copyWith(on: false));
  if (!context.mounted) return;
  context.toast(
    w.medicinesCantRing,
    kind: ToastKind.failed,
    icon: EmdIcons.bellSlash,
    action: w.medicinesSettings,
    onAction: () => unawaited(tools.openPhoneSettings()),
  );
}
