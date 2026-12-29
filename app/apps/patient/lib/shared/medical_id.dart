import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// The Medical ID as the people who help read it: blood group, allergies, conditions, medicines, who to call.

/// What is taken now. Null: it did not load, which is not the same as none.
final currentMedicinesProvider = Provider.autoDispose<List<Medicine>?>(
  (ref) => ref.watch(medicinesProvider).value?.where((m) => m.status == MedicineStatus.active).toList(),
);

/// The one who is called first. Null: nobody is saved, or it did not load.
final firstContactProvider = Provider.autoDispose<Contact?>((ref) {
  final all = ref.watch(contactsProvider).value ?? const [];
  return all.where((c) => c.callFirst).firstOrNull ?? all.firstOrNull;
});

/// Whether responders find the basics on the Medical ID. Null: it is not known yet, so nobody is told off.
final medicalIdReadyProvider = Provider.autoDispose<bool?>((ref) {
  final id = ref.watch(medicalIdProvider).value;
  return id == null ? null : id.bloodGroup != null && id.heightCm != null && id.weightKg != null;
});

extension ReloadMedicalId on WidgetRef {
  /// Asks again for every part of the Medical ID that did not load.
  void reloadMedicalId() {
    for (final part in [medicalIdProvider, personProvider, medicinesProvider, contactsProvider]) {
      if (read(part).hasError) invalidate(part);
    }
  }
}

extension BloodSign on BloodGroup {
  /// "O+", "AB−"
  String get sign {
    final positive = name.endsWith('Positive');
    return '${name.replaceAll(RegExp('Positive|Negative'), '').toUpperCase()}${positive ? '+' : '−'}';
  }
}

extension PersonWords on BuildContext {
  String relationOf(ContactRelation relation) => words.contactRelation(relation.name);
  String sexOf(PersonSex sex) => words.personSex(sex.name);
}

/// The part of the body or the reading that a condition is about. For a clinician to confirm.
final _conditions = {
  RegExp('diabet|sugar|मधुमेह|शुगर|डायबिटीज', caseSensitive: false): Obj.glucose,
  RegExp('asthma|copd|lung|breath|दमा|अस्थमा|फेफड़|साँस', caseSensitive: false): Obj.lungs,
  RegExp('pressure|hypertens|रक्तचाप|बीपी', caseSensitive: false): Obj.cuff,
  RegExp('heart|cardi|arrhythm|दिल|हृदय', caseSensitive: false): Obj.heart,
  RegExp('kidney|renal|गुर्द|किडनी', caseSensitive: false): Obj.kidney,
  RegExp('liver|hepat|लिवर|यकृत', caseSensitive: false): Obj.liver,
  RegExp('epilep|stroke|migraine|मिर्गी|लकवा|माइग्रेन', caseSensitive: false): Obj.brain,
  RegExp('thyroid|थायर', caseSensitive: false): Obj.thyroid,
  RegExp('arthrit|joint|गठिया|जोड़', caseSensitive: false): Obj.joint,
};

Obj conditionObj(String condition) =>
    _conditions.entries.where((e) => e.key.hasMatch(condition)).firstOrNull?.value ?? Obj.mannequin;

/// The Medical ID in five lines, for a page that shows what others can read. A part the person hides says so, and one that did not load
/// never looks like none.
class MedicalIdLines extends ConsumerWidget {
  const MedicalIdLines({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicines = ref.watch(currentMedicinesProvider), first = ref.watch(firstContactProvider);
    return AsyncView(
      ref.watch(medicalIdProvider),
      onRetry: ref.reloadMedicalId,
      builder: (context, id) => EmdFactLines([
        FactLine(context.words.medicalIdBlood, id.bloodGroup?.sign ?? context.words.notRecorded),
        _list(context, context.words.medicalIdAllergies, id.allergies, shown: id.shown.allergies, tone: Tone.bad),
        _list(context, context.words.medicalIdConditions, id.conditions, shown: id.shown.conditions),
        _list(
          context,
          context.words.medicalIdMedicines,
          [
            for (final m in medicines ?? const <Medicine>[]) [m.name, ?m.strength].join(' '),
          ],
          shown: id.shown.medicines,
          known: medicines != null,
        ),
        _list(
          context,
          context.words.medicalIdFirst,
          [if (first != null) '${first.name}, ${first.phone}'],
          shown: id.shown.contacts,
          known: ref.watch(contactsProvider).hasValue,
        ),
      ]),
    );
  }

  FactLine _list(
    BuildContext context,
    String name,
    List<String> all, {
    required bool shown,
    bool known = true,
    Tone tone = Tone.plain,
  }) {
    if (!shown) return FactLine(name, context.words.medicalIdHidden, Tone.warn);
    if (!known) return FactLine(name, context.words.medicalIdNotLoaded, Tone.warn);
    return all.isEmpty ? FactLine(name, context.words.medicalIdNone, Tone.muted) : FactLine(name, all.join(', '), tone);
  }
}
