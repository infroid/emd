import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'patient_words.dart';

/// One line of a prescription or of a ward, as the check needs it. [mg]: what it comes to in a day, null when that is not certain.
typedef RxLine = ({String name, double? mg});

RxLine rxLine(PrescribedMedicine m) => (name: m.name, mg: mgPerDay(m));

/// What the app can say of one medicine before somebody signs it. A visit, a correction and a ward all ask here, so that they say the same.
/// "Not known" and "not checked" are answers too, and never read as "fine". The names, families and limits: for a clinician to confirm.
@immutable
class RxCheck {
  /// [all]: every line that is taken at the same time, this one too.
  RxCheck(RxLine line, Iterable<RxLine> all, {Iterable<String> allergies = const [], int? age, double? kg})
    : name = line.name,
      hits = [
        for (final a in allergies)
          if (allergyHits(a, line.name)) a,
      ],
      known = medicineIsKnown(line.name),
      dose = dayDose(line.name, [for (final l in all) (l.name, l.mg)], age: age, kg: kg),
      perKg = age != null && age < 18 && kg != null && line.mg != null ? line.mg! / kg : null;
  final String name;

  /// The allergies that forbid it.
  final List<String> hits;
  final bool known;

  /// Null: the dose was not checked.
  final DayDose? dose;

  /// What a child gets in a day for each kg, in mg.
  final double? perKg;
  bool get tooMuch => dose?.over ?? false;
}

extension CheckWords on BuildContext {
  String _mg(num n) => '${say.number(n, decimals: n < 10 ? 1 : 0)} mg';

  /// "104,000 mg a day, the most is 4,000 mg".
  String tooMuch(DayDose d) => words.checkTooMuch(_mg(d.perDay), _mg(d.most));

  /// "163 mg for each kg a day, the most is 60".
  String perKgOf(RxCheck c) => c.dose?.perKg == null
      ? words.checkPerKg(_mg(c.perKg!))
      : words.checkPerKgMost(_mg(c.perKg!), say.number(c.dose!.perKg!));

  /// What was not checked, in one line: names that are on no list, doses without a limit, clashes between medicines. Null: nothing was left.
  String? notChecked({required Iterable<String> names, required Iterable<String> doses, required bool clashes}) {
    final all = [
      ...names,
      if (doses.isNotEmpty) words.checkDoseOf(doses.join(', ')),
      if (clashes) words.checkClashes,
    ].join(', ');
    return all.isEmpty ? null : firstLetterUp(all);
  }

  /// What has to be seen on the line itself: a name that nobody knows, a dose that is too high, and for a child the dose for each kg.
  List<Widget> checkMarks(RxCheck c, {String? reason}) => [
    if (!c.known) Words.small(words.checkNotKnown, tone: Tone.warn),
    if (c.tooMuch) Words.small(tooMuch(c.dose!), tone: reason == null ? Tone.bad : Tone.warn),
    if (c.perKg != null) Words.small(perKgOf(c), tone: c.tooMuch ? Tone.warn : Tone.muted),
    if (reason != null) Words.small(reason, tone: Tone.warn),
  ];
}
