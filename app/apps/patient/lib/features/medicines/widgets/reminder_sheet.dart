import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../medicine_texts.dart';
import '../medicines_controller.dart';
import 'reminders_sheet.dart';

/// Opens one reminder to change its time and days. Nothing changes before "Done".
Future<void> askReminder(BuildContext context, Reminder reminder) =>
    context.sheet<void>((_) => _ReminderSheet(reminder));

class _ReminderSheet extends ConsumerStatefulWidget {
  const _ReminderSheet(this.reminder);
  final Reminder reminder;

  @override
  ConsumerState<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends ConsumerState<_ReminderSheet> {
  late int _at = widget.reminder.at;
  late Set<int> _days = widget.reminder.days;
  late String _name = widget.reminder.label ?? '';
  bool _tried = false;

  Future<void> _pickTime() async {
    final at = await context.askTime(context.words.medicinesTime, start: _at);
    if (at != null && mounted) setState(() => _at = at);
  }

  void _toggle(int day) => setState(() => _days = _days.contains(day) ? _days.difference({day}) : {..._days, day});

  Future<void> _save() async {
    if (_days.isEmpty) return setState(() => _tried = true);
    final own = isOwnReminder(widget.reminder), name = _name.trim();
    final label = own ? (name.isEmpty ? context.words.medicinesReminder : name) : null;
    await turnReminder(context, ref, widget.reminder.copyWith(at: _at, days: _days, on: true, label: label));
    if (mounted) context.closeSheet<void>();
  }

  void _remove() {
    ref.read(remindersProvider.notifier).remove(widget.reminder.id);
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, own = isOwnReminder(widget.reminder);
    final kept = own && ref.watch(remindersProvider).any((r) => r.id == widget.reminder.id);
    return EmdSheet(
      title: reminderName(context, widget.reminder),
      foot: [
        EmdButton(w.medicinesDone, onPressed: _save),
        if (kept) EmdButton.quiet(w.medicinesRemove, red: true, onPressed: _remove),
      ],
      children: [
        if (own) ...[
          EmdField(
            w.medicinesName,
            start: _name,
            capitals: TextCapitalization.sentences,
            onChanged: (name) => _name = name,
          ),
          const Gap(),
        ],
        EmdPicker(w.medicinesTime, value: context.say.clock(_at), icon: EmdIcons.clock, onPressed: _pickTime),
        const Gap(),
        Semantics(
          container: true,
          label: w.medicinesDays,
          child: Row(
            spacing: EmdSpace.s,
            children: [
              for (final day in everyDay)
                Expanded(
                  child: EmdPill(
                    context.dayLetter(day),
                    say: context.dayName(day),
                    on: _days.contains(day),
                    tight: true,
                    onPressed: () => _toggle(day),
                  ),
                ),
            ],
          ),
        ),
        if (_tried && _days.isEmpty) ...[const Gap.s(), EmdNote(w.medicinesPickDay, tone: Tone.bad, alert: true)],
      ],
    );
  }
}
