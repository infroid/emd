import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'people.dart';
import 'sample_desk.dart';

const noAllergyKnown = PatientAllergies(status: AllergyStatus.noneKnown, names: []);
const allergiesNotAsked = PatientAllergies(status: AllergyStatus.notAsked, names: []);

/// What is known of the allergies of each patient, by the id of the person. There is one answer for the whole house: the file, the visit,
/// the ward and the counter all read it here.
final allergiesProvider = AsyncNotifierProvider<AllergiesKeeper, Map<String, PatientAllergies>>(AllergiesKeeper.new);

class AllergiesKeeper extends SampleDesk<Map<String, PatientAllergies>> {
  @override
  Map<String, PatientAllergies> filled() => {
    'sunita': const PatientAllergies(status: AllergyStatus.known, names: ['penicillin']),
    'vikasp': const PatientAllergies(status: AllergyStatus.known, names: ['Sulfa']),
    'aarav': const PatientAllergies(status: AllergyStatus.known, names: ['Peanut']),
    for (final seen in ['leena', 'meena', 'girish', 'noor', 'peter', 'shobha', 'dev', 'ila']) seen: noAllergyKnown,
  };
  @override
  Map<String, PatientAllergies> empty() => const {};

  /// What the patient says now takes the place of what was there, also in their visit of today as long as it is not signed.
  Future<void> write(String person, PatientAllergies now) async {
    final day = await ref.read(clinicDayProvider.future);
    for (final v in day.queue) {
      if (personOf(v.patientId) == person) await ref.read(clinicRepository).recordAllergies(v.id, now);
    }
    await change((all) => {...all, person: now});
  }
}

extension AllergiesOf on Map<String, PatientAllergies> {
  /// Somebody who is not in here was not asked. That never reads as "none".
  PatientAllergies of(String? person) => this[person] ?? allergiesNotAsked;
}
