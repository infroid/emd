import 'package:emd_data/emd_data.dart' show sameMedicine;

import 'doses.dart';

/// How soon after a dose the next one may follow, and how much fits into one day. Only for what has a limit that is the same for everybody;
/// where each number comes from: `docs/findings/warning-limits-staff.md`. For a clinician to confirm.
const _limits = {'Paracetamol': (gap: 4 * 60, mgInADay: 4000)};

/// Any other medicine "when needed", as long as its order says nothing about the gap. An assumption, for a clinician to confirm.
const neededGap = 4 * 60;

/// A child under this age gets at most [_childDoses] doses in a day, as the amount goes by weight.
const _childUnder = 12, _childDoses = 4;

/// Why a dose has to wait: until [from], in minutes since midnight, or today is [full].
typedef DoseWait = ({int? from, bool full});

/// Whether [name] may be given [now], after what was given today. Null: yes.
DoseWait? waitFor(String name, String strength, Iterable<DueDose> chart, int now, {int? age, bool whenNeeded = false}) {
  final limit = _limits.entries.where((e) => sameMedicine(e.key, name)).firstOrNull?.value;
  final given = [
    for (final d in chart)
      if (d.end == DoseEnd.given && sameMedicine(d.name, name)) d,
  ];
  if (given.isEmpty) return null;
  if (limit != null) {
    final sum = given.fold(mgOf(strength), (sum, d) => sum + mgOf(d.strength));
    final full = age != null && age < _childUnder ? given.length >= _childDoses : sum > limit.mgInADay;
    if (full) return (from: null, full: true);
  }
  final gap = limit?.gap ?? (whenNeeded ? neededGap : null);
  if (gap == null) return null;
  final next = given.map((d) => d.time).reduce((a, b) => a > b ? a : b) + gap;
  return now < next ? (from: next, full: false) : null;
}

/// "650 mg" and "1 g" in milligrams. What cannot be read counts as a full gram, so that a day is rather full too early.
double mgOf(String strength) {
  final m = RegExp(r'^(\d+(?:[.,]\d+)?) ?(mg|g)$').firstMatch(strength.trim().toLowerCase());
  return m == null ? 1000 : double.parse(m[1]!.replaceAll(',', '.')) * (m[2] == 'g' ? 1000 : 1);
}
