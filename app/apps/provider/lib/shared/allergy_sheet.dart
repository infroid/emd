import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'busy.dart';
import 'patient_words.dart';

/// Is the patient allergic to a medicine? "None known" is an answer of its own: an empty field never means it.
class AllergySheet extends ConsumerStatefulWidget {
  const AllergySheet(this.name, this.before, {super.key, required this.save});

  /// Of the patient. Null: not known yet.
  final String? name;
  final PatientAllergies before;
  final Future<void> Function(PatientAllergies now) save;

  @override
  ConsumerState<AllergySheet> createState() => _AllergySheetState();
}

class _AllergySheetState extends ConsumerState<AllergySheet> with Busy {
  PatientAllergies get _before => widget.before;
  late final _names = TextEditingController(text: _before.names.join(', '));
  bool _missing = false;

  @override
  void dispose() {
    _names.dispose();
    super.dispose();
  }

  Future<void> _save(PatientAllergies now) async {
    if (!await attempt(() => widget.save(now)) || !mounted) return;
    context.toast(context.allergyLine(now));
    context.closeSheet<void>();
  }

  Future<void> _known() async {
    final names = [
      for (final name in _names.text.split(RegExp('[,;\n]')))
        if (name.trim().isNotEmpty) name.trim(),
    ];
    if (names.isEmpty) return setState(() => _missing = true);
    await _save(PatientAllergies(status: AllergyStatus.known, names: names));
  }

  /// Taking away an allergy that is on file needs a second yes.
  Future<void> _none() async {
    if (_before.status == AllergyStatus.known) {
      final w = context.words;
      if (!await context.sure(w.allergyRemove(_before.names.join(', ')), action: w.lineRemove)) return;
    }
    await _save(const PatientAllergies(status: AllergyStatus.noneKnown, names: []));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.allergyAsk(context.firstNameOf(widget.name)),
      foot: [
        EmdButton(w.save, onPressed: busy ? null : _known),
        EmdButton.secondary(w.allergyNoneKnown, onPressed: busy ? null : _none),
      ],
      children: [
        EmdField(
          w.lineMedicine,
          controller: _names,
          hint: w.allergyMedicineHint,
          help: w.allergyMoreThanOne,
          error: _missing ? w.allergyNeeded : null,
          onChanged: (_) => _missing ? setState(() => _missing = false) : null,
        ),
      ],
    );
  }
}
