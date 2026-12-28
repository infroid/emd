import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/prescription_words.dart';
import '../visit_reminders.dart';

/// A switch for every dose of the day. Pressing the line changes its time.
class RemindersSheet extends ConsumerStatefulWidget {
  const RemindersSheet(this.visit, {super.key});
  final MyVisit visit;

  @override
  ConsumerState<RemindersSheet> createState() => _RemindersSheetState();
}

class _RemindersSheetState extends ConsumerState<RemindersSheet> {
  bool _refused = false;

  Future<void> _switch(VisitDose dose, {required bool on}) async {
    final done = await ref.read(visitRemindersKeeper).setOn(dose, on: on);
    if (mounted) setState(() => _refused = !done);
  }

  Future<void> _time(VisitDose dose, int now) async {
    final at = await context.askTime(dose.medicine.fullName, start: now);
    if (at != null) ref.read(visitRemindersKeeper).setTime(dose, at);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, set = ref.watch(visitRemindersProvider(widget.visit.id)), doses = dosesOf(widget.visit);
    return EmdSheet(
      title: w.linkPagesRemindMe,
      sub: w.linkPagesTapForTime,
      foot: [EmdButton(w.done, onPressed: context.closeSheet<void>)],
      children: [
        if (_refused) ...[
          EmdNote(
            w.linkPagesNoNotifications,
            tone: Tone.warn,
            alert: true,
            action: w.linkPagesOpenSettings,
            onAction: () => ref.read(phoneToolsProvider).openPhoneSettings(),
          ),
          const Gap(),
        ],
        for (final d in doses) _dose(context, d, set[d.id]),
        if (doses.any((d) => d.medicine.days != null)) ...[const Gap(), Words.small(w.linkPagesRemindersGoOn)],
      ],
    );
  }

  Widget _dose(BuildContext context, VisitDose d, Reminder? reminder) {
    final at = reminder?.at ?? d.usualTime, food = context.foodOf(d.medicine)?.toLowerCase();
    final sub = [context.say.clock(at), ?food].join(', ');
    return EmdRow(
      d.medicine.fullName,
      obj: d.part.obj,
      sub: sub,
      onPressed: () => _time(d, at),
      end: EmdSwitch(
        on: reminder?.on ?? false,
        label: '${d.medicine.fullName}, $sub',
        onChanged: (on) => _switch(d, on: on),
      ),
    );
  }
}
