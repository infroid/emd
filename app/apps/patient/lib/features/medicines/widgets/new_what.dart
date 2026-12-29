import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicine_draft.dart';
import '../medicine_forms.dart';
import 'forms_sheet.dart';
import 'new_form.dart';

/// Name and form. The form is picked by sight, and never picked for the person.
class NewWhat extends StatelessWidget {
  const NewWhat(this.form, {super.key});
  final NewForm form;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = form.draft, picked = d.form;
    // one from the long list takes the last place of the short one
    final shown = picked == null || commonForms.contains(picked) ? commonForms : [...commonForms.take(7), picked];
    void pick(MedicineForm f) => form.set((d) => d.pickForm(f));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NewSpot(
          form,
          Missing.name,
          child: EmdField(
            w.medicinesPackName,
            start: d.name,
            hint: w.medicinesPackNameEg,
            capitals: TextCapitalization.sentences,
            error: form.wrong.contains(Missing.name) ? w.medicinesNameMissing : null,
            onChanged: (name) => form.set((d) => d.name = name),
          ),
        ),
        EmdSection(w.medicinesWhatForm),
        NewSpot(
          form,
          Missing.form,
          error: w.medicinesFormMissing,
          child: EmdKeys.big([
            for (final f in shown)
              KeyItem(context.formOf(f), obj: medicineObj(f), on: f == picked, onPressed: () => pick(f)),
            KeyItem(
              w.medicinesMore,
              icon: EmdIcons.threeDots,
              say: w.medicinesSayForms(MedicineForm.values.length),
              onPressed: () async {
                final f = await context.sheet<MedicineForm>((_) => FormsSheet(chosen: picked));
                if (f != null) pick(f);
              },
            ),
          ]),
        ),
      ],
    );
  }
}
