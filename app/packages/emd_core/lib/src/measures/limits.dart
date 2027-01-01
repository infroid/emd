import 'measure.dart';

enum Side { low, high }

/// A value beyond a published limit. [urgent]: so far beyond that help comes first and measuring again second.
typedef Danger = ({Side side, bool urgent});

/// The published limits of one measure for an adult. Null: no number was found, so the app says nothing.
///
/// For a clinician to confirm, every number. Where each comes from: `docs/findings/warning-limits.md`.
class Limit {
  const Limit({this.below, this.above, this.from, this.secondFrom, this.urgentBelow});

  /// Low: less than this. High: more than this.
  final num? below, above;

  /// High: this and more. For blood pressure, where either number counts.
  final num? from, secondFrom;

  /// So low that help comes first.
  final num? urgentBelow;
}

/// Indian sources, and one from elsewhere where India has no number.
const limits = <String, Limit>{
  // low: NHM, module for staff nurses, page 12 ("15/15 rule"), and ICMR STW type 1 diabetes. High: ICMR STW type 1 diabetes, from there on
  // ketones are checked. India has no number for type 2
  'glucose': _sugar,
  'glucoseAfter': _sugar,
  // high: ICMR STW hypertension in adults, May 2026. Low: AIIMS Triage Protocol, its upper number only
  'bp': Limit(below: 90, from: 180, secondFrom: 120),
  // AIIMS Triage Protocol, red, "without fever"
  'hr': Limit(below: 50, above: 120),
  // below 94: MoHFW, home isolation, 2021, "immediate medical attention". Below 90: AIIMS Triage Protocol, red, and MoHFW, severe, 2022
  'oxygen': Limit(below: 94, urgentBelow: 90),
  // high: AIIMS Triage Protocol, red. Low: not from India, CDC (below 95 °F). NDMA calls it an emergency and gives no number
  'temp': Limit(below: 35, above: 39),
  // AIIMS Triage Protocol, red
  'breaths': Limit(below: 10, above: 22),
};
const _sugar = Limit(below: 70, above: 250);

/// Whether a value lies beyond a published limit, and on which side. Null: it does not, or there is no limit.
Danger? dangerOf(Measure measure, num value, [num? second]) {
  final l = limits[measure.id];
  if (l == null) return null;
  if (l.below != null && value < l.below!) {
    return (side: Side.low, urgent: l.urgentBelow != null && value < l.urgentBelow!);
  }
  final high =
      l.above != null && value > l.above! ||
      l.from != null && value >= l.from! ||
      l.secondFrom != null && second != null && second >= l.secondFrom!;
  return high ? (side: Side.high, urgent: false) : null;
}
