import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// From when to when our own notifications wait. What the person set themselves, and SOS, always come through.
class QuietSheet extends ConsumerWidget {
  const QuietSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = ref.watch(quietHoursProvider), keeper = ref.read(quietHoursProvider.notifier);
    Future<void> ask(String title, int start, QuietHours Function(int at) to) async {
      final at = await context.askTime(title, start: start);
      if (at != null) keeper.set(to(at));
    }

    return EmdSheet(
      title: w.remindersQuiet,
      foot: [EmdButton(w.remindersDone, onPressed: context.closeSheet<void>)],
      children: [
        EmdRow(
          w.remindersQuietOn,
          obj: Obj.moon,
          sub: w.remindersStillRing,
          end: EmdSwitch(
            on: now.on,
            label: w.remindersQuietOn,
            onChanged: (on) => keeper.set(QuietHours(from: now.from, to: now.to, on: on)),
          ),
        ),
        if (now.on) ...[
          const Gap(),
          EmdPicker(
            w.remindersFrom,
            value: context.say.clock(now.from),
            icon: EmdIcons.clock,
            onPressed: () => ask(w.remindersFrom, now.from, (at) => QuietHours(from: at, to: now.to)),
          ),
          const Gap(),
          EmdPicker(
            w.remindersTo,
            value: context.say.clock(now.to),
            icon: EmdIcons.clock,
            onPressed: () => ask(w.remindersTo, now.to, (at) => QuietHours(from: now.from, to: at)),
          ),
        ],
      ],
    );
  }
}
