import 'package:emd_ui/emd_ui.dart' show Obj;

/// One thing that is measured, with the usual range of a grown-up. Outside of it a ward calls the doctor. Every number here is for a
/// clinician to confirm.
enum Vital {
  oxygen('%', 94, 100, 50, 100, Obj.lungs),
  pulse('', 60, 100, 20, 260, Obj.heart),
  breaths('', 12, 20, 4, 90, Obj.nose),
  heat('°C', 36, 37.5, 30, 44, Obj.thermometer),
  upper('mmHg', 100, 140, 50, 280, Obj.cuff),
  lower('mmHg', 60, 90, 25, 200, Obj.cuff),
  sugar('mg/dL', 70, 200, 20, 900, Obj.glucose),
  weight('kg', null, null, 1, 300, Obj.scale),
  height('cm', null, null, 30, 230, Obj.scale);

  const Vital(this.unit, this.lo, this.hi, this.least, this.most, this.obj);
  final String unit;

  /// Null: no number is out of range by itself, as with a weight.
  final double? lo, hi;

  /// Below or above it is a slip of the finger.
  final double least, most;
  final Obj obj;

  int get decimals => this == Vital.heat || this == Vital.weight ? 1 : 0;

  bool slip(double value) => value < least || value > most;

  /// Outside the usual range of a grown-up.
  bool off(double value) => (lo != null && value < lo!) || (hi != null && value > hi!);

  /// So far out that a doctor is told at once, in a clinic and at a home too.
  bool alarm(double value, int? age) {
    final d = dangerOf(this, age);
    return (d.under != null && value < d.under!) || (d.from != null && value >= d.from!);
  }

  /// Red while it is typed. A child has no usual range here, only the limits for its age.
  bool red(double value, int? age) => grownUp(age) ? off(value) : alarm(value, age);
}

/// Null: a grown-up whose age nobody wrote down.
bool grownUp(int? age) => age == null || age >= 18;

/// A doctor is told at once about a value under [under], and about one from [from] on. Null: no limit on that side.
typedef Danger = ({double? under, double? from});

/// The limits for one age in years. Those of grown-ups are the same as in the patient app. Where each one comes from, Indian where there is
/// one: `docs/findings/warning-limits.md` and `warning-limits-staff.md` beside it. For a clinician to confirm.
Danger dangerOf(Vital v, int? age) => grownUp(age) ? _grown(v) : _child(v, age!);

Danger _grown(Vital v) => switch (v) {
  Vital.oxygen => (under: 94, from: null),
  Vital.pulse => (under: 50, from: 121),
  Vital.breaths => (under: 10, from: 23),
  Vital.heat => (under: 35, from: 39.1),
  Vital.upper => (under: 90, from: 180),
  Vital.lower => (under: null, from: 120),
  Vital.sugar => (under: 70, from: 251),
  Vital.weight || Vital.height => (under: null, from: null),
};

/// The app knows years only. Under one year it takes the limits of the youngest where these are stricter.
Danger _child(Vital v, int age) => switch (v) {
  Vital.oxygen => (under: 92, from: null),
  Vital.pulse => (under: 60, from: age < 1 ? 181 : 121),
  Vital.breaths => (
    under: 10,
    from: switch (age) {
      < 1 => 50,
      < 5 => 40,
      _ => 21,
    },
  ),
  Vital.heat => (under: 35.5, from: age < 1 ? 37.5 : 39.1),
  Vital.upper => (under: age < 1 ? 70 : (age < 10 ? 70 + 2.0 * age : 90), from: 140),
  Vital.lower => (under: null, from: 90),
  Vital.sugar => (under: 70, from: 251),
  Vital.weight || Vital.height => (under: null, from: null),
};
