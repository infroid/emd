import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../medicine_draft.dart';
import '../medicine_texts.dart';
import 'course_sheet.dart';
import 'new_form.dart';
import 'new_interval.dart';
import 'times_sheet.dart';

/// At parts of the day, by the clock or as needed. Then food, and for how long.
class NewWhen extends StatelessWidget {
  const NewWhen(this.form, {super.key});
  final NewForm form;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = form.draft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSeg(
          label: w.medicinesHowOften,
          options: [
            (MedicineScheduleKind.timesOfDay, w.medicinesByTimes),
            (MedicineScheduleKind.interval, w.medicinesByClock),
            (MedicineScheduleKind.asNeeded, w.medicinesAsNeeded),
          ],
          chosen: d.kind,
          onChanged: (kind) => form.set((d) => d.kind = kind),
        ),
        const Gap.slab(),
        switch (d.kind) {
          MedicineScheduleKind.timesOfDay => NewSpot(
            form,
            Missing.times,
            error: w.medicinesTimesMissing,
            child: _parts(context),
          ),
          MedicineScheduleKind.interval => NewInterval(form),
          MedicineScheduleKind.asNeeded => EmdMoment(
            w.medicinesNoFixed,
            obj: medicineObj(d.form!),
            words: w.medicinesNoFixedDo,
            small: true,
          ),
        },
        const Gap.slab(),
        EmdSlab(children: _rows(context)),
      ],
    );
  }

  Widget _parts(BuildContext context) => EmdKeys.big(columns: 2, [
    for (final part in DayPart.values)
      KeyItem(
        context.words.dayPart(part.name),
        obj: part.obj,
        sub: _timesIn(context, part),
        on: form.draft.times.any((t) => DayPart.of(t) == part),
        onPressed: () => form.set((d) => d.togglePart(part)),
      ),
  ]);

  String? _timesIn(BuildContext context, DayPart part) {
    final times = form.draft.times.where((t) => DayPart.of(t) == part);
    return times.isEmpty ? null : times.map(context.clockShort).join(', ');
  }

  List<Widget> _rows(BuildContext context) {
    final w = context.words, d = form.draft, first = d.startsOn;
    return [
      if (d.kind == MedicineScheduleKind.timesOfDay && d.times.isNotEmpty)
        EmdRow(
          w.medicinesTimes,
          obj: Obj.clock,
          sub: d.times.map(context.clockShort).join(', '),
          onPressed: () => context.sheet<void>((_) => TimesSheet(form)),
        ),
      EmdRow(
        d.food == null ? w.medicinesFoodAsk : context.foodOf(d.food!),
        obj: Obj.calorie,
        onPressed: () async {
          final food = await context.askOne(w.medicinesFoodAsk, FoodTiming.values, say: context.foodOf, chosen: d.food);
          if (food != null) form.set((d) => d.food = food);
        },
      ),
      EmdRow(
        context.lengthOf(d.courseDays),
        obj: Obj.calendar,
        sub: first == null ? null : w.medicinesFrom(context.say.date(first)),
        onPressed: () => context.sheet<void>((_) => CourseSheet(form)),
      ),
    ];
  }
}
