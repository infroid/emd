import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';

/// The first line of every page about a patient. A tap asks for the allergies, or puts them right.
class AllergyRow extends StatelessWidget {
  const AllergyRow(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context) {
    final a = visit.allergies;
    return EmdRow(
      context.allergyLine(a),
      obj: Obj.allergy,
      danger: a.status == AllergyStatus.known,
      sub: a.status == AllergyStatus.notAsked ? context.words.consultAskFirst : null,
      subTone: Tone.warn,
      onPressed: () => context.sheet<void>((_) => AllergySheet(visit)),
    );
  }
}

/// Is the patient allergic to a medicine? "None known" is an answer of its own: an empty field never means it.
class AllergySheet extends ConsumerStatefulWidget {
  const AllergySheet(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  ConsumerState<AllergySheet> createState() => _AllergySheetState();
}

class _AllergySheetState extends ConsumerState<AllergySheet> with Busy {
  PatientAllergies get _before => widget.visit.allergies;
  late final _names = TextEditingController(text: _before.names.join(', '));
  bool _missing = false;

  @override
  void dispose() {
    _names.dispose();
    super.dispose();
  }

  Future<void> _save(PatientAllergies now) async {
    if (!await attempt(() => ref.read(clinicRepository).recordAllergies(widget.visit.id, now)) || !mounted) return;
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
      if (!await context.sure(w.consultRemoveAllergy(_before.names.join(', ')), action: w.consultRemove)) return;
    }
    await _save(const PatientAllergies(status: AllergyStatus.noneKnown, names: []));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.consultIsAllergic(context.firstNameOf(widget.visit.name)),
      foot: [
        EmdButton(w.save, onPressed: busy ? null : _known),
        EmdButton.secondary(w.consultNoneKnown, onPressed: busy ? null : _none),
      ],
      children: [
        EmdField(
          w.consultMedicine,
          controller: _names,
          hint: w.consultMedicineHint,
          help: w.consultMoreThanOne,
          error: _missing ? w.consultAllergyNeeded : null,
          onChanged: (_) => _missing ? setState(() => _missing = false) : null,
        ),
      ],
    );
  }
}
