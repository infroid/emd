import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// How a patient of the clinic is written everywhere in the app.
extension PatientWords on BuildContext {
  /// Somebody who walked in may have no name yet.
  String patientName(String? name) => name ?? words.walkIn;

  /// "Sunita", or "the patient" inside a sentence and "The patient" at its start.
  String firstNameOf(String? name, {bool starts = false}) =>
      name?.split(' ').first ?? (starts ? words.thePatientFirst : words.thePatient);

  /// "52, female". Null when neither is recorded.
  String? ageAndSex(int? age, PatientSex? sex) {
    final parts = [if (age != null) '$age', if (sex != null) words.sex(sex.name)];
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// "Penicillin allergy". Not asked never reads as none.
  String allergyLine(PatientAllergies a) => switch (a.status) {
    AllergyStatus.known => words.allergyTo(firstLetterUp(a.names.join(', '))),
    AllergyStatus.noneKnown => words.allergyNone,
    AllergyStatus.notAsked => words.allergyNotAsked,
  };

  /// "12 min ago", and the day once it was not today.
  String ago(DateTime at) {
    final past = say.now.difference(at);
    if (past.inMinutes < 1) return words.agoNow;
    if (past.inMinutes < 60) return words.agoMinutes(past.inMinutes);
    return past.inHours < 12 ? words.agoHours(past.inHours) : say.dayTime(at);
  }

  /// "1 h 35 min".
  String span(int minutes) => say.span(
    Duration(minutes: minutes),
    hours: words.hoursShort,
    minutes: words.minutesShort,
  );
}

String firstLetterUp(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// "Dr. Nair" where the room is short.
String shortName(String name) =>
    name.startsWith('Dr. ') && name.split(' ').length > 2 ? 'Dr. ${name.split(' ').last}' : name;

/// The face of a patient. Without a name: the outline of a person.
class PatientFace extends StatelessWidget {
  const PatientFace(this.name, {super.key}) : large = false;
  const PatientFace.large(this.name, {super.key}) : large = true;
  final String? name;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final initials = initialsOf(name ?? ''), pic = name == null ? null : pictureOf(name!);
    final icon = name == null ? EmdIcons.person : null;
    return large ? EmdAvatar.large(initials, pic: pic, icon: icon) : EmdAvatar(initials, pic: pic, icon: icon);
  }
}

/// "+919000004417" as people read it: "+91 90000 04417".
String sayPhone(String full) => full.replaceFirstMapped(RegExp(r'^\+91(\d{5})(\d{5})$'), (m) => '+91 ${m[1]} ${m[2]}');
