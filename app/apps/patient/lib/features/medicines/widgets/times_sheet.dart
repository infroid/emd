import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import 'new_form.dart';

/// The exact time of each dose of a day.
class TimesSheet extends StatefulWidget {
  const TimesSheet(this.form, {super.key});
  final NewForm form;

  @override
  State<TimesSheet> createState() => _TimesSheetState();
}

class _TimesSheetState extends State<TimesSheet> {
  Future<void> _move(int time) async {
    final to = await context.askTime(context.words.medicinesTime, start: time);
    if (to == null || !mounted) return;
    setState(() => widget.form.set((d) => d.moveTime(time, to)));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.medicinesTimes,
      foot: [EmdButton(w.medicinesDone, onPressed: context.closeSheet<void>)],
      children: [
        EmdSlab(
          children: [
            for (final t in widget.form.draft.times)
              EmdRow(
                context.say.clock(t),
                sub: w.dayPart(DayPart.of(t).name),
                obj: DayPart.of(t).obj,
                onPressed: () => _move(t),
              ),
          ],
        ),
      ],
    );
  }
}
