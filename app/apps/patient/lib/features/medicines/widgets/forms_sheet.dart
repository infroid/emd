import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicine_forms.dart';

/// Every form, to look through or to search. Answers with the one that was picked.
class FormsSheet extends StatefulWidget {
  const FormsSheet({super.key, this.chosen});
  final MedicineForm? chosen;

  @override
  State<FormsSheet> createState() => _FormsSheetState();
}

class _FormsSheetState extends State<FormsSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words, asked = _query.trim(), q = asked.toLowerCase();
    final found = [
      for (final f in MedicineForm.values)
        // the English word is found too, whatever the language of the app
        if (context.formOf(f).toLowerCase().contains(q) || f.name.toLowerCase().contains(q.replaceAll(' ', ''))) f,
    ];
    return EmdSheet(
      title: w.medicinesAllForms,
      foot: [EmdButton.quiet(w.close, onPressed: context.closeSheet<MedicineForm>)],
      children: [
        EmdSearch(w.medicinesFindForm, onChanged: (text) => setState(() => _query = text)),
        if (q.isEmpty)
          for (final MapEntry(key: group, value: forms) in formGroups.entries) ...[
            EmdSection(w.medicinesFormGroup(group)),
            _keys(context, forms),
          ]
        else ...[
          const Gap.slab(),
          if (found.isEmpty)
            Semantics(liveRegion: true, child: Words(w.medicinesNoForm(asked), tone: Tone.muted))
          else
            _keys(context, found),
        ],
      ],
    );
  }

  Widget _keys(BuildContext context, List<MedicineForm> forms) => EmdKeys.big([
    for (final f in forms)
      KeyItem(context.formOf(f), obj: medicineObj(f), on: f == widget.chosen, onPressed: () => context.closeSheet(f)),
  ]);
}
