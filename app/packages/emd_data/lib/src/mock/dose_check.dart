/// How much of one medicine a day may hold. **Every limit here is from a published source and waits for a clinician**: each with its source
/// is in `docs/findings/dose-limits.md`. What is not on the list was not checked, and the apps say so.
library;

import 'dart:math';

import 'package:emd_api/emd_api.dart';

import 'medicine_check.dart';

/// The most in a day, in mg: for an adult, and for a child for each kg of weight. Null for a child: the sources have no number.
typedef _Most = ({num adult, num? childPerKg});

const Map<String, _Most> _most = {
  'paracetamol': (adult: 4000, childPerKg: 60),
  'ibuprofen': (adult: 2400, childPerKg: 40),
  'diclofenac': (adult: 150, childPerKg: null),
  'aspirin': (adult: 4000, childPerKg: null),
  'tramadol': (adult: 400, childPerKg: null),
  'metformin': (adult: 2500, childPerKg: null),
  'glimepiride': (adult: 8, childPerKg: null),
  'glibenclamide': (adult: 20, childPerKg: null),
  'amlodipine': (adult: 10, childPerKg: null),
  'telmisartan': (adult: 80, childPerKg: null),
  'ramipril': (adult: 20, childPerKg: null),
  'enalapril': (adult: 40, childPerKg: null),
  'hydrochlorothiazide': (adult: 50, childPerKg: null),
  'atenolol': (adult: 100, childPerKg: null),
};

/// What a day of one ingredient comes to, beside the most that the sources allow. All in mg.
class DayDose {
  const DayDose(this.ingredient, this.perDay, this.most, {this.perKg, this.kg});
  final String ingredient;
  final double perDay;
  final num most;

  /// For a child: the most for each kg, and the weight it was held against.
  final num? perKg;
  final double? kg;
  bool get over => perDay > most;
}

const _inMg = {'mcg': .001, 'mg': 1.0, 'g': 1000.0};

/// "500 mg" or "250 mg/5 ml", in mg. For a liquid: in one ml.
double? _strengthOf(String? strength, {required bool liquid}) {
  final m = RegExp(
    r'^\s*(\d+(?:\.\d+)?)\s*(mcg|mg|g)(?:\s*/\s*(\d+(?:\.\d+)?)?\s*ml)?\s*$',
    caseSensitive: false,
  ).firstMatch(strength ?? '');
  if (m == null || liquid != m[0]!.toLowerCase().contains('ml')) return null;
  return double.parse(m[1]!) * _inMg[m[2]!.toLowerCase()]! / (liquid ? double.parse(m[3] ?? '1') : 1);
}

/// What a line of a prescription comes to in a day, in mg. Null when that is not certain, as with words instead of times.
double? mgPerDay(PrescribedMedicine m) {
  final amount = m.amount, times = m.times, liquid = m.unit == PrescribedUnit.ml;
  final counts = liquid || m.unit == PrescribedUnit.tablet || m.unit == PrescribedUnit.capsule;
  if (!counts || amount == null || times == null || times.isEmpty || m.instructions != null) return null;
  final each = _strengthOf(m.strength, liquid: liquid);
  return each == null ? null : each * amount * times.length;
}

/// "1.5" and "g", as one dose of a ward, in mg. Null: not a weight.
double? mgIn(num amount, String unit) => switch (_inMg[unit]) {
  final each? => amount * each,
  null => null,
};

/// Holds [medicine] against the most in a day, together with [all] other lines of the same ingredient. Null: **not checked**, because the
/// ingredient has no limit here, the amount or the age is not certain, or the weight of a child is missing.
DayDose? dayDose(String medicine, Iterable<(String name, double? mg)> all, {required int? age, double? kg}) {
  final inside = ingredientsOf(medicine);
  final most = inside.length == 1 ? _most[inside.first] : null;
  if (most == null || age == null) return null;
  final child = age < 18, perKg = child ? most.childPerKg : null;
  if (child && (perKg == null || kg == null)) return null;
  final same = [
    for (final (name, mg) in all)
      if (ingredientsOf(name).contains(inside.first)) ingredientsOf(name).length == 1 ? mg : null,
  ];
  final sum = same.nonNulls.fold(0.0, (a, b) => a + b);
  final top = perKg == null ? most.adult : min(most.adult, perKg * kg!);
  final found = DayDose(inside.first, sum, top, perKg: perKg, kg: child ? kg : null);
  return same.contains(null) && !found.over ? null : found;
}
