import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicine_texts.dart';
import 'new_form.dart';

/// Everything once more before it is saved, and for a new one how many there are.
class NewCheck extends StatelessWidget {
  const NewCheck(this.form, {super.key, required this.onEdit, required this.checked});
  final NewForm form;
  final VoidCallback onEdit;

  /// The allergies could be read.
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = form.draft, obj = medicineObj(d.form!), dose = d.perDose, route = d.route;
    final way = route == null ? null : w.medicineRoute('${route.name}${d.side?.name ?? ''}');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWho(
          initials: '',
          name: d.name.trim(),
          pic: obj,
          sub: '${d.strength.trim()}, ${context.formOf(d.form!).toLowerCase()}',
        ),
        const Gap(),
        if (dose == null)
          EmdNote(w.medicinesDontKnowNote, title: w.medicinesNoAmount, tone: Tone.warn)
        else
          Words(
            [w.medicinesEachTime(context.amount(dose)), ?way?.toLowerCase()].join(', '),
            strong: true,
            center: true,
          ),
        const Gap(),
        EmdSigns(_signs(context)),
        if (!checked) ...[const Gap(), EmdNote(w.medicinesNotChecked, tone: Tone.warn)],
        if (form.isNew) _Supply(form),
        EmdSection(w.medicinesDetails, action: w.medicinesEdit, onAction: onEdit),
        EmdFactLines(_facts(context)),
      ],
    );
  }

  List<SignItem> _signs(BuildContext context) {
    final w = context.words, d = form.draft;
    return switch (d.kind) {
      MedicineScheduleKind.timesOfDay => [
        for (final part in {for (final t in d.times) DayPart.of(t)})
          SignItem(d.times.where((t) => DayPart.of(t) == part).map(context.clockShort).join(', '), obj: part.obj),
      ],
      MedicineScheduleKind.interval => [SignItem(context.howOften(d.input.schedule), obj: Obj.clock)],
      MedicineScheduleKind.asNeeded => [SignItem(w.medicinesAsNeeded, obj: Obj.clock)],
    };
  }

  List<FactLine> _facts(BuildContext context) {
    final w = context.words, d = form.draft, length = context.lengthOf(d.courseDays), first = d.startsOn;
    return [
      if (d.kind == MedicineScheduleKind.timesOfDay)
        FactLine(form.isNew ? w.medicinesReminders : w.medicinesTimes, d.times.map(context.say.clock).join(', ')),
      if (d.food != null) FactLine(w.medicinesFood, context.foodOf(d.food!)),
      FactLine(w.medicinesLength, first == null ? length : w.medicinesLengthFrom(length, context.say.date(first))),
      if (d.ingredient.trim().isNotEmpty) FactLine(w.medicinesIngredient, d.ingredient.trim()),
      if (d.prescriber.trim().isNotEmpty) FactLine(w.medicinesBy, d.prescriber.trim()),
      if (d.notes.trim().isNotEmpty) FactLine(w.medicinesNotes, d.notes.trim()),
    ];
  }
}

/// How many there are, and when to tell that they run out. Both stay on this phone. Nothing is filled in for the person: without a count
/// the medicine is "Not counted", and no alert is promised.
class _Supply extends StatelessWidget {
  const _Supply(this.form);
  final NewForm form;

  void _count(String text) => form.set((d) {
    final n = num.tryParse(text.trim().replaceAll(',', '.'));
    d
      ..left = n == null || n < 0 ? null : n
      ..leftTyped = text;
  });

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = form.draft, days = d.lasts != null;
    final wrong = d.leftTyped.trim().isNotEmpty && d.left == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(context.unitTitle(unitOfForm(d.form!))),
        EmdField(
          w.medicinesHaveIf,
          start: d.leftTyped,
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          help: d.left == null ? w.medicinesNotCounted : null,
          error: wrong ? w.medicinesHaveWrong : null,
          onChanged: _count,
        ),
        if (d.left != null) ...[
          const Gap(),
          EmdSlab(
            children: [
              EmdRow(
                w.medicinesAlert,
                sub: days ? w.medicinesDaysBefore(d.alert.round()) : null,
                end: EmdStepper(
                  value: d.alert,
                  less: '${w.medicinesAlert}, ${w.medicinesLess}',
                  more: '${w.medicinesAlert}, ${w.medicinesMoreOf}',
                  onChanged: (n) => form.set((d) => d.alert = n),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
