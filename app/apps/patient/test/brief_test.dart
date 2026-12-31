import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/brief/brief_controller.dart';
import 'package:emd_patient/shared/research_fit.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart' show UniqueKey;

final _today = Day(2026, 6, 12), _seven = _today.at(7 * 60);

Medicine _medicine(String id, List<String> at) => Medicine(
  id: id,
  status: MedicineStatus.active,
  name: 'Medicine $id',
  form: MedicineForm.tablet,
  schedule: MedicineSchedule(
    kind: MedicineScheduleKind.timesOfDay,
    times: [for (final t in at) MedicineTime(partOfDay: MedicinePartOfDay.morning, at: t)],
  ),
  refillsLeft: 1,
);

DoseDay _doses(DateTime now, {List<TakenDose> taken = const []}) => DoseDay(
  now: now,
  plan: planFor(_today, [
    _medicine('a', ['08:00', '20:00']),
    _medicine('b', ['09:00']),
  ]),
  taken: taken,
);

MeasureNow _sugar(num value, {bool alerts = true}) => MeasureNow(
  measure: measureOf('glucose'),
  readings: [Reading(measure: 'glucose', at: _seven, value: value)],
  target: const Target(low: 80, high: 110),
  now: _seven,
  alerts: alerts,
);

Notification _news(NotificationKind kind, {bool read = false}) =>
    Notification(id: kind.name, kind: kind, at: _seven, read: read);

void main() {
  test('five lines at most, in the fixed order, and what does not fit falls off the end', () {
    final lines = briefLines(
      now: _seven,
      measures: [_sugar(100), _sugar(120), _sugar(70)],
      doses: _doses(_seven),
      toMeasure: {measureOf('weight'): 420, measureOf('bp'): 1200},
      news: [_news(NotificationKind.labResult), _news(NotificationKind.recordsSynced)],
      steps: [
        Step(id: '1', title: 'Late', by: _today.add(-3)),
        Step(id: '2', title: 'Not yet', by: _today.add(3)),
      ],
    );
    expect(lines.map((l) => l.runtimeType), [OffTarget, ToMeasure, DosesDue, FromClinic, LateSteps]);
    expect((lines[0] as OffTarget).more, 1);
    expect((lines[1] as ToMeasure).measures.single.id, 'weight', reason: 'blood pressure is for the evening');
    expect((lines[2] as DosesDue).medicines.length, 2);
    expect((lines[3] as FromClinic).news.length, 1, reason: 'that records were copied is no message of a clinic');
  });

  test('says nothing about a target when alerts are not allowed', () {
    expect(briefLines(now: _seven, measures: [_sugar(120, alerts: false)]), isEmpty);
  });

  test('a dose counts until it was taken, one after noon is not of the morning', () {
    final now = _today.at(13 * 60), taken = TakenDose(medicineId: 'a', at: now, planned: _doses(now).plan.first.id);
    final line =
        briefLines(
              now: now,
              doses: _doses(now, taken: [taken]),
            ).single
            as DosesDue;
    expect(line.medicines.single.id, 'b');
    expect(line.at, _today.at(9 * 60));
  });

  testWidgets('shows last night, the lines of today, and opens what they are about', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/brief'));
    expect(find.text('6 h 42 min'), findsOneWidget);
    expect(find.text('Foot check'), findsOneWidget);
    expect(find.text('Today’s read'), findsNothing, reason: 'nobody asked the person yet');
    phone.memory.read(readTopicsProvider.notifier).useMedicalId();
    await phone.wait();
    expect(find.text('Today’s read'), findsOneWidget);
    expect(phone.memory.read(phoneSettingsProvider).seenBriefOn, _today);
    await phone.press(RegExp('Lipid panel is in'));
    expect(phone.page, 'recordDetail');
    await phone.press('Back');
    expect(find.text('Lipid panel is in'), findsNothing, reason: 'it was opened');
  });

  testWidgets('without a connection it shows the saved copies, and else says what is missing', (tester) async {
    await openPhone(tester, const PatientApp(first: '/brief'), change: (s) => s.offline = true);
    expect(find.text('Foot check'), findsOneWidget);
    expect(find.text('Lipid panel is in'), findsOneWidget);
    expect(find.textContaining('missing'), findsNothing);

    final other = await openPhone(
      tester,
      PatientApp(key: UniqueKey(), first: '/brief'),
      change: (s) => s
        ..offline = true
        ..usedBefore = false,
    );
    expect(find.text('Medicines and messages missing'), findsOneWidget);
    other.server.switches.offline = false;
    other.server.switches.failingCalls.add('listNotifications');
    await other.press('Reload');
    expect(find.text('Messages missing'), findsOneWidget);
    other.server.switches.failingCalls.clear();
    await other.press('Try again');
    expect(find.text('Messages missing'), findsNothing);
    expect(find.text('Lipid panel is in'), findsOneWidget);
  });

  testWidgets('a skipped question stays empty, an answer can be changed', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/brief'));
    List<Reading> today(String id) => [
      for (final r in phone.memory.read(readingsProvider))
        if (r.measure == id && r.at.indiaDay == _today) r,
    ];
    await phone.press('3 quick questions');
    expect(phone.page, 'briefAsk');
    await phone.press('So so');
    await phone.press('Next');
    await phone.press('Skip');
    expect(today('sleepSaid'), isEmpty, reason: 'nothing is kept before the end');
    await phone.press('No');
    await phone.press('Save');
    expect(find.text('Answers saved on this phone'), findsOneWidget);
    expect(today('sleepSaid').single.value, 1);
    expect(today('energy'), isEmpty);
    expect(today('pain').single.value, 0);

    await phone.press('Change your answers');
    await phone.press('Badly');
    await phone.press('Next');
    await phone.press('Skip');
    await phone.press('Save');
    expect(today('sleepSaid').single.value, 2);
    expect(today('pain').single.value, 0);
  });

  testWidgets('whoever skips everything is told that nothing was saved', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/brief/questions'));
    final before = phone.memory.read(readingsProvider).length;
    for (var i = 0; i < 3; i++) {
      await phone.press('Skip');
    }
    expect(find.text('No answer saved'), findsOneWidget);
    expect(phone.memory.read(readingsProvider).length, before);
  });
}
