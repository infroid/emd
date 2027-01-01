import 'package:emd_api/emd_api.dart';

import 'india_time.dart';

/// Whether a dose of this medicine can be logged at all. A missing amount or route is never guessed: the prescriber has to add it.
bool canLogDose(Medicine m) => m.amountPerDose != null && m.route != null;

/// One dose of the plan for a day.
class PlannedDose {
  const PlannedDose({required this.medicine, required this.at, required this.nth});
  final Medicine medicine;

  /// When it is due.
  final DateTime at;

  /// The first, second, … dose of this medicine on its day.
  final int nth;

  /// The same dose on the same day always has the same id.
  String get id => '${medicine.id}@${at.indiaDay.iso}#$nth';
}

/// One dose the person says they took.
class TakenDose {
  const TakenDose({required this.medicineId, required this.at, this.planned, this.used = 1});
  final String medicineId;
  final DateTime at;

  /// How much it took from the count at home, so that it can be given back. 0 when nothing was left to count down.
  final num used;

  /// The [PlannedDose.id] it was for. Null: an extra one.
  final String? planned;
}

/// How long ago a dose of last night still matters after midnight. For a clinician to confirm.
const lastNight = Duration(hours: 6);

/// The moment a person means with a time of day when they log a dose: today, or yesterday evening when it is just past midnight. Any other
/// time that has not come yet stays ahead, and nothing can be logged for it.
DateTime takenAt(int minuteOfDay, DateTime now) {
  final today = now.indiaDay.at(minuteOfDay), before = now.indiaDay.add(-1).at(minuteOfDay);
  return today.isAfter(now) && now.difference(before) <= lastNight ? before : today;
}

enum DoseState { taken, overdue, later }

/// Whether [day] lies in the course of a medicine. Before its first day nothing is due, and after its last one nothing is asked for any
/// more. Without a length it is ongoing. For a clinician to confirm.
bool onCourse(Medicine m, Day day) {
  final first = m.startsOn, days = m.courseDays;
  if (first == null) return true;
  final since = day.since(first);
  return since >= 0 && (days == null || since < days);
}

/// The doses planned for [day], in the order of the day. Only medicines with fixed times have a plan: "as needed" and
/// "every 6 hours" depend on the last dose.
List<PlannedDose> planFor(Day day, Iterable<Medicine> medicines) {
  final plan = [
    for (final m in medicines)
      if (m.status == MedicineStatus.active && onCourse(m, day))
        for (final (i, t) in (m.schedule?.times ?? const <MedicineTime>[]).indexed)
          // a medicine that came at noon has no late dose from this morning, and no missed week behind it
          if (m.addedAt == null || !day.at(minutesOf(t.at)).isBefore(m.addedAt!))
            PlannedDose(medicine: m, at: day.at(minutesOf(t.at)), nth: i + 1),
  ];
  final order = {for (final (i, d) in plan.indexed) d: i};
  return plan..sort((a, b) => a.at == b.at ? order[a]! - order[b]! : a.at.compareTo(b.at));
}

/// The doses of one day and what became of them.
class DoseDay {
  DoseDay({required this.now, required this.plan, required Iterable<TakenDose> taken})
    : _all = [...taken],
      _taken = {
        for (final t in taken)
          if (t.planned != null) t.planned!: t,
      };

  final DateTime now;
  final List<PlannedDose> plan;
  final List<TakenDose> _all;
  final Map<String, TakenDose> _taken;

  /// A dose stays on the front page until an hour after it was due, and appears there six hours before.
  static const late = Duration(hours: 1), ahead = Duration(hours: 6);

  TakenDose? takenOf(PlannedDose d) => _taken[d.id];

  /// How many doses of one medicine were taken on this day, also those nobody planned.
  int takenOn(String medicineId) =>
      _all.where((t) => t.medicineId == medicineId && t.at.indiaDay == now.indiaDay).length;
  int plannedOn(String medicineId) => plan.where((d) => d.medicine.id == medicineId).length;

  /// The doses that can be marked. One whose amount nobody wrote down cannot, so it is not counted: else the day is never done.
  List<PlannedDose> get counted => [
    for (final d in plan)
      if (canLogDose(d.medicine)) d,
  ];
  int get takenCount => counted.where((d) => _taken.containsKey(d.id)).length;

  DoseState stateOf(PlannedDose d) => _taken.containsKey(d.id)
      ? DoseState.taken
      : d.at.isBefore(now)
      ? DoseState.overdue
      : DoseState.later;

  /// Open doses worth showing now, the oldest first.
  List<PlannedDose> get open => [
    for (final d in plan)
      if (!_taken.containsKey(d.id) && d.at.difference(now) >= -late && d.at.difference(now) <= ahead) d,
  ];

  /// The dose to offer: the most urgent one that can be logged.
  PlannedDose? get next => open.where((d) => canLogDose(d.medicine)).firstOrNull;

  /// Open doses with a missing amount or route. They wait for the prescriber.
  List<PlannedDose> get blocked => [
    for (final d in open)
      if (!canLogDose(d.medicine)) d,
  ];

  /// The first dose of the day that is still open and can be marked, whenever it is due.
  PlannedDose? get firstOpen => counted.where((d) => !_taken.containsKey(d.id)).firstOrNull;
}

/// Which planned dose a dose of [medicineId] at [at] was for, if nobody said. It is the nearest one, if it is still open and due
/// within the hour. Any other dose is an extra one, and tonight's stays on the list. A once-a-day medicine taken early counts as today's
/// dose: asking for it again would invite a double one. For a clinician to confirm.
PlannedDose? doseFor(String medicineId, DateTime at, DoseDay day) {
  final slots = day.plan.where((d) => d.medicine.id == medicineId).toList();
  if (slots.isEmpty) return null;
  Duration away(PlannedDose d) => d.at.difference(at).abs();
  final near = slots.reduce((a, b) => away(b) < away(a) ? b : a);
  final by = slots.length > 1 || at.isAfter(day.now) ? at : day.now;
  final due = !near.at.isAfter(by.add(DoseDay.late));
  return due && day.takenOf(near) == null ? near : null;
}

/// What a medicine is counted in at home: the unit of its pack. One the person added has no pack, so its form says it.
MedicineUnit countUnitOf(Medicine m) => m.pack?.unit ?? unitOfForm(m.form);

MedicineUnit unitOfForm(MedicineForm form) => switch (form) {
  MedicineForm.tablet || MedicineForm.sublingual => MedicineUnit.tablet,
  MedicineForm.capsule => MedicineUnit.capsule,
  MedicineForm.lozenge => MedicineUnit.lozenge,
  MedicineForm.suppository => MedicineUnit.suppository,
  MedicineForm.patch => MedicineUnit.patch,
  MedicineForm.syrup || MedicineForm.suspension => MedicineUnit.ml,
  MedicineForm.eyeDrops || MedicineForm.earDrops => MedicineUnit.drop,
  MedicineForm.nasalSpray => MedicineUnit.spray,
  MedicineForm.inhaler => MedicineUnit.puff,
  MedicineForm.cream || MedicineForm.ointment || MedicineForm.gel => MedicineUnit.g,
  MedicineForm.nebulizer || MedicineForm.injection || MedicineForm.ivDrip => MedicineUnit.dose,
};

/// How much one dose takes from the count. The amount, if both are in the same unit (2 g of a gel), else one: a puff, a pen or a bottle
/// counts as one. "In each eye" takes it twice.
num packUnitsPerDose(Medicine m) {
  final dose = m.amountPerDose;
  return dose == null || dose.unit != countUnitOf(m) ? 1 : dose.amount * (m.side == MedicineSide.both ? 2 : 1);
}
