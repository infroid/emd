import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicine_draft.dart';
import '../medicine_forms.dart';
import 'new_form.dart';

/// Strength, ingredient and prescriber, as they stand on the pack.
class NewStrength extends ConsumerWidget {
  const NewStrength(this.form, {super.key, required this.checked});
  final NewForm form;

  /// The allergies could be read, so the names are compared with them.
  final bool checked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, d = form.draft, example = strengthExample(d.form);
    final none = ref.watch(medicalIdProvider).value?.allergies.isEmpty ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWho(initials: '', name: d.name.trim(), pic: medicineObj(d.form!), sub: context.formOf(d.form!)),
        const Gap(),
        NewSpot(
          form,
          Missing.strength,
          child: EmdField(
            w.medicinesPackStrength,
            start: d.strength,
            hint: w.medicinesSuchAs(example),
            error: form.wrong.contains(Missing.strength) ? w.medicinesStrengthWrong(example) : null,
            onChanged: (text) => form.set((d) => d.strength = text),
          ),
        ),
        const Gap(),
        EmdField(
          w.medicinesIngredientIf,
          start: d.ingredient,
          hint: w.medicinesIngredientEg,
          help: !checked ? w.medicinesNotChecked : (none ? w.medicinesNoAllergies : w.medicinesChecked),
          capitals: TextCapitalization.sentences,
          onChanged: (text) => form.set((d) => d.ingredient = text),
        ),
        const Gap(),
        EmdField(
          w.medicinesByIf,
          start: d.prescriber,
          hint: w.medicinesByEg,
          capitals: TextCapitalization.words,
          onChanged: (text) => form.set((d) => d.prescriber = text),
        ),
      ],
    );
  }
}
