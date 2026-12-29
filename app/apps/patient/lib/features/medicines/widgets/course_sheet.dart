import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../medicine_texts.dart';
import 'new_form.dart';

/// For how long, from which day, and a note.
class CourseSheet extends StatefulWidget {
  const CourseSheet(this.form, {super.key});
  final NewForm form;

  @override
  State<CourseSheet> createState() => _CourseSheetState();
}

class _CourseSheetState extends State<CourseSheet> {
  /// 0 stands for ongoing.
  static const _usual = {3, 5, 7, 10, 14, 30};
  static const _year = 365;

  Future<void> _pickFirst(Day start) async {
    final today = context.say.now.indiaDay;
    final day = await context.askDay(
      context.words.medicinesFirstDay,
      start: start,
      first: (start < today ? start : today).add(-_year),
      last: today.add(_year),
    );
    if (day != null && mounted) setState(() => widget.form.set((d) => d.startsOn = day));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = widget.form.draft, first = d.startsOn ?? context.say.now.indiaDay;
    final lengths = {..._usual, ?d.courseDays}.toList()..sort();
    return EmdSheet(
      title: w.medicinesHowLong,
      foot: [EmdButton(w.medicinesDone, onPressed: context.closeSheet<void>)],
      children: [
        EmdPills(
          label: w.medicinesHowLong,
          options: [for (final days in lengths) (days, context.lengthOf(days)), (0, w.medicinesOngoing)],
          chosen: {d.courseDays ?? 0},
          onChanged: (days) => setState(() => widget.form.set((d) => d.courseDays = days == 0 ? null : days)),
        ),
        const Gap(),
        EmdPicker(
          w.medicinesFirstDay,
          value: d.startsOn == null ? '' : context.say.date(first),
          icon: EmdIcons.calendar,
          onPressed: () => _pickFirst(first),
        ),
        const Gap(),
        EmdField(
          w.medicinesNotesIf,
          start: d.notes,
          hint: w.medicinesNotesEg,
          capitals: TextCapitalization.sentences,
          onChanged: (text) => widget.form.set((d) => d.notes = text),
        ),
      ],
    );
  }
}
