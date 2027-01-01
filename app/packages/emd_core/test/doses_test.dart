import 'package:emd_api/emd_api.dart';
import 'package:emd_core/emd_core.dart';
import 'package:test/test.dart';

Medicine med(
  String id,
  List<String> times, {
  num? amount = 1,
  MedicineUnit unit = MedicineUnit.tablet,
  MedicineUnit? pack,
  Day? from,
  int? days,
}) => Medicine(
  id: id,
  status: MedicineStatus.active,
  name: id,
  form: MedicineForm.tablet,
  amountPerDose: amount == null ? null : MedicineQuantity(amount: amount, unit: unit),
  route: MedicineRoute.oral,
  schedule: MedicineSchedule(
    kind: MedicineScheduleKind.timesOfDay,
    times: [for (final t in times) MedicineTime(partOfDay: MedicinePartOfDay.morning, at: t)],
  ),
  pack: pack == null ? null : MedicineQuantity(amount: 60, unit: pack),
  startsOn: from,
  courseDays: days,
);

final now = DateTime.utc(2026, 6, 12, 7, 35), today = now.indiaDay; // 1:05 PM in India
DateTime at(String time) => today.at(minutesOf(time));

void main() {
  final twice = med('twice', ['08:00', '20:00']), night = med('night', ['21:00']), noon = med('noon', ['12:30']);
  final unknown = med('unknown', ['12:45'], amount: null);
  final all = [twice, night, noon, unknown], plan = planFor(today, all);
  DoseDay day([List<TakenDose> taken = const []]) => DoseDay(now: now, plan: plan, taken: taken);

  test('the plan follows the clock in India', () {
    expect(plan.map((d) => d.medicine.id), ['twice', 'noon', 'unknown', 'twice', 'night']);
    expect(plan.first.at, DateTime.utc(2026, 6, 12, 2, 30));
    expect(plan.first.id, 'twice@2026-06-12#1');
  });

  test('the front page offers the most urgent dose that can be logged, and never one without an amount', () {
    expect(day().next!.medicine.id, 'noon');
    expect(day().blocked.single.medicine.id, 'unknown');
    expect(day().stateOf(plan.first), DoseState.overdue);
    expect(day().open.map((d) => d.id), isNot(contains(plan.first.id)), reason: 'five hours late: no longer offered');
    expect(day().open.map((d) => d.medicine.id), isNot(contains('night')), reason: 'eight hours ahead');
  });

  test('a dose counts for the nearest open one that is due within the hour', () {
    expect(doseFor('twice', at('08:10'), day())!.nth, 1);
    expect(doseFor('twice', at('19:10'), day())!.nth, 2);
    expect(doseFor('twice', at('15:00'), day()), isNull, reason: 'the evening dose stays on the list');
  });

  test('a once-a-day dose taken early is still the dose of today', () {
    final afternoon = DoseDay(now: at('20:30'), plan: plan, taken: const []);
    expect(doseFor('night', at('14:00'), afternoon), isNotNull);
    expect(doseFor('night', at('13:00'), day()), isNull);
  });

  test('a second dose in the same slot is an extra one', () {
    final taken = [TakenDose(medicineId: 'noon', at: at('12:30'), planned: plan[1].id)];
    expect(doseFor('noon', at('12:40'), day(taken)), isNull);
    expect(day(taken).takenCount, 1);
  });

  test('a dose nobody can mark is not counted, so the day can be done', () {
    expect(day().counted, hasLength(4));
    final taken = [for (final d in day().counted) TakenDose(medicineId: d.medicine.id, at: d.at, planned: d.id)];
    expect(day(taken).takenCount, day().counted.length);
    expect(day(taken).firstOpen, isNull);
    expect(day(taken).blocked, hasLength(1), reason: 'it still says what is missing');
  });

  test('just past midnight, late last night was yesterday, and any other time to come stays ahead', () {
    final late = today.at(5), noon = at('12:00');
    expect(takenAt(23 * 60 + 50, late), today.add(-1).at(23 * 60 + 50));
    expect(takenAt(2, late), today.at(2));
    expect(takenAt(8 * 60, late).isAfter(late), isTrue);
    expect(takenAt(22 * 60, noon).isAfter(noon), isTrue);
  });

  test('a dose takes its amount from the pack only when both are counted alike', () {
    expect(packUnitsPerDose(med('gel', [], amount: 2, unit: MedicineUnit.g, pack: MedicineUnit.g)), 2);
    expect(packUnitsPerDose(med('pen', [], amount: 20, unit: MedicineUnit.unit, pack: MedicineUnit.dose)), 1);
  });

  test('without a pack the form says what is counted, so two tablets are two', () {
    expect(countUnitOf(med('added', [])), MedicineUnit.tablet);
    expect(packUnitsPerDose(med('added', [], amount: 2)), 2);
  });

  test('nothing is due before the first day of a course or after its last one', () {
    final week = med('week', ['08:00'], from: today, days: 7);
    int due(int away) => planFor(today.add(away), [week]).length;
    expect([-1, 0, 6, 7].map(due), [0, 1, 1, 0]);
  });
}
