import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/allergies.dart';
import '../../../shared/allergy_sheet.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/people.dart';

/// Asks about the allergies of the patient of a visit. The file gets the answer too. Without a file it stays on the visit.
void askAllergies(BuildContext context, ClinicVisit visit) {
  final memory = ProviderScope.containerOf(context, listen: false), person = personOf(visit.patientId);
  context.sheet<void>(
    (_) => AllergySheet(
      visit.name,
      visit.allergies,
      save: (now) => person == null
          ? memory.read(clinicRepository).recordAllergies(visit.id, now)
          : memory.read(allergiesProvider.notifier).write(person, now),
    ),
  );
}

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
      onPressed: () => askAllergies(context, visit),
    );
  }
}
