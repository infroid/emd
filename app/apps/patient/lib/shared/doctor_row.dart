import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// One doctor as a row, the same everywhere: the face, the name and one line about them.
///
/// `DoctorRow(d.name, sub: context.words.specialityDoctor(d.speciality))` says who it is. With [picked] it is a choice.
class DoctorRow extends StatelessWidget {
  const DoctorRow(this.name, {super.key, this.fact, this.sub, this.subTone = Tone.muted, this.picked, this.onPressed})
    : large = false,
      value = null;

  /// With the face in full size, for a list in which people compare doctors.
  const DoctorRow.large(
    this.name, {
    super.key,
    this.fact,
    this.sub,
    this.subTone = Tone.muted,
    this.value,
    this.onPressed,
  }) : large = true,
       picked = null;

  final String name;

  /// What to choose by, on a line of its own, such as the next free time.
  final String? fact;
  final String? sub;
  final Tone subTone;

  /// What a visit costs.
  final String? value;
  final bool? picked;
  final VoidCallback? onPressed;
  final bool large;

  @override
  Widget build(BuildContext context) => EmdRow(
    name,
    lead: large
        ? EmdAvatar.large(initialsOf(name), pic: pictureOf(name))
        : EmdAvatar(initialsOf(name), pic: pictureOf(name), size: 60),
    fact: fact,
    sub: sub,
    subTone: subTone,
    value: value,
    picked: picked,
    onPressed: onPressed,
  );
}

extension DoctorFacts on Doctor {
  /// Found in the register of their council. Without it nobody can book them, write to them or choose them as main doctor.
  bool get verified => registration != null;

  /// What a visit of this kind costs and how long it is. Null: they do not offer it.
  DoctorFee? feeFor(VisitKind kind) => fees.where((fee) => fee.kind == kind).firstOrNull;
}

extension DoctorWords on BuildContext {
  /// "3.4 km". Null while the person has no home address.
  String? kmOf(Doctor d) =>
      d.distanceMetres == null ? null : words.doctorKm(say.number(d.distanceMetres! / 1000, decimals: 1));

  /// "3.4 km away". Null while the person has no home address.
  String? awayOf(Doctor d) =>
      d.distanceMetres == null ? null : words.doctorAway(say.number(d.distanceMetres! / 1000, decimals: 1));
}
