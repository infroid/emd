import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

extension on Phone {
  Future<void> type(int field, String text) async {
    await tester.enterText(find.byType(EditableText).at(field), text);
    await wait();
  }
}

void main() {
  List<Reading> of(Phone phone, String id) =>
      phone.memory.read(readingsProvider).where((r) => r.measure == id).toList();

  testWidgets('blood pressure takes both numbers and refuses what can not be', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/measures/bp'));
    final before = of(phone, 'bp').length;
    await phone.press('Log a reading');
    await phone.type(0, '128');
    await phone.press('Save');
    expect(find.text('Enter a number'), findsOneWidget, reason: 'the second number is missing');
    await phone.type(1, '900');
    expect(find.text('Check this number'), findsOneWidget);
    await phone.type(1, '130');
    await phone.press('Save');
    expect(find.text('Must be the lower one'), findsOneWidget);
    expect(of(phone, 'bp').length, before, reason: 'nothing was logged so far');
    await phone.type(1, '82');
    await phone.press('Save');
    expect(of(phone, 'bp').last.value, 128);
    expect(of(phone, 'bp').last.low, 82);
    expect(find.text('Blood pressure saved'), findsOneWidget);
    expect(find.text('128/82'), findsWidgets);
  });

  testWidgets('a reading can be undone right away', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/measures/bp'));
    final before = of(phone, 'bp').length;
    await phone.press('Log a reading');
    await phone.type(0, '128');
    await phone.type(1, '82');
    await phone.press('Save');
    await phone.press('Undo');
    expect(of(phone, 'bp').length, before);
  });

  testWidgets('a value far off is asked about once, then leads to a new try, the doctor and 112', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/measures/glucose'));
    final before = of(phone, 'glucose').length;
    await phone.press('Log a reading');
    await phone.type(0, '324');
    await phone.press('Save');
    expect(find.text('Is this right?'), findsOneWidget);
    expect(find.text('Last 112 mg/dL'), findsOneWidget);
    expect(of(phone, 'glucose').length, before, reason: 'nothing is saved before the answer');
    await phone.press('Change it');
    await phone.type(0, '342');
    await phone.press('Save');
    await phone.press('Yes, save it');
    expect(of(phone, 'glucose').last.value, 342);
    expect(find.text('In an emergency, call '), findsWidgets);
    expect(find.text('Fasting sugar is high'), findsOneWidget);
    await phone.press('Message Dr. Rao');
  });

  testWidgets('a low sugar says that it is low and what to do, also the second time', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/measures/glucose'));
    for (final value in ['62', '58']) {
      await phone.press(value == '62' ? 'Log a reading' : 'Measure again');
      await phone.type(0, value);
      await phone.press('Save');
      if (find.text('Is this right?').evaluate().isNotEmpty) await phone.press('Yes, save it');
      expect(of(phone, 'glucose').last.value, num.parse(value));
      expect(find.text('Fasting sugar is low'), findsOneWidget, reason: value);
      expect(find.textContaining('one tablespoon of sugar'), findsWidgets, reason: value);
    }
    await phone.press('Close');
    expect(find.text('Low'), findsOneWidget, reason: 'the page of the value says it too');
    expect(find.textContaining('one tablespoon of sugar'), findsOneWidget);
  });

  testWidgets('a very low oxygen calls 112 first, and stands under breathing', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/measures/oxygen'));
    await phone.press('Log a reading');
    await phone.type(0, '82');
    await phone.press('Save');
    expect(find.text('Oxygen in blood is low'), findsOneWidget);
    expect(find.text('Call 112'), findsOneWidget);
    expect(measureOf('oxygen').topic, Topic.breath);
  });

  testWidgets('a wrong reading is corrected in its place, or removed', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/measures/bp'));
    final before = of(phone, 'bp').length, old = of(phone, 'bp').last;
    await tester.ensureVisible(find.text('All readings'));
    await phone.wait();
    await phone.press(RegExp('^All readings'));
    await phone.press(RegExp('^124/79'));
    expect(find.text('124'), findsOneWidget, reason: 'the fields hold what was typed');
    await phone.type(0, '134');
    await phone.press('Save');
    expect(of(phone, 'bp').length, before);
    expect(of(phone, 'bp').last.value, 134);
    expect(of(phone, 'bp').last.at, old.at);
    await phone.press(RegExp('^134/79'));
    await phone.press('Remove');
    expect(of(phone, 'bp').length, before - 1);
  });

  testWidgets('a total of the day takes the place of today, it is never added up', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health'));
    await phone.press('Log a reading');
    await phone.press(RegExp('^Steps'));
    expect(find.text("Replaces today's 6,420"), findsOneWidget);
    await phone.type(0, '7,000');
    await phone.press('Save');
    expect(phone.memory.read(measureProvider('steps')).last!.value, 7000);
  });

  testWidgets('a value outside its target says so and leads to the doctor, before the chart', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/measures/glucose'));
    final advice = tester.getTopLeft(find.textContaining('3 readings in a row above target')).dy;
    expect(advice, lessThan(tester.getTopLeft(find.text('Last 14 readings')).dy));
    await phone.press(RegExp('^Message Dr. Rao'));
    expect(phone.page, 'chat');
  });

  testWidgets('what is not tracked does not ring', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/plan'));
    Reminder reminder() => phone.memory.read(remindersProvider).singleWhere((r) => r.about == 'glucose');
    expect(reminder().on, isTrue);
    await tester.tap(find.byType(EmdSwitch).first);
    await phone.wait();
    expect(reminder().on, isFalse);
    expect(find.text('Off. Please tell Dr. Rao.'), findsOneWidget);
    await tester.tap(find.byType(EmdSwitch).first);
    expect(reminder().on, isTrue);
  });

  testWidgets('a late check-up is only done with a day', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/to-do'));
    bool done() => phone.memory.read(stepsProvider).singleWhere((s) => s.id == 's3').done;
    await phone.press(RegExp('^Foot check'));
    await phone.press('Close');
    expect(done(), isFalse, reason: 'no day was given');
    await phone.press(RegExp('^Foot check'));
    await phone.press('Set');
    expect(done(), isTrue);
    expect(phone.memory.read(measureProvider('footCheck')).old, isFalse);
    expect(find.text('Book the foot check'), findsNothing);
  });

  testWidgets('doses that could not be loaded are never shown as fine', (tester) async {
    await openPhone(
      tester,
      const PatientApp(first: '/health'),
      size: const Size(390, 2400),
      change: (s) => s
        ..failingCalls.add('listMedicines')
        ..usedBefore = false,
    );
    expect(find.text('Not checked'), findsOneWidget);
  });

  testWidgets('a doctor gets the page only after "Share", exactly as shown, and it can be stopped', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/for-doctor'));
    expect(phone.memory.read(doctorViewsProvider).value, isEmpty);
    await phone.press('Choose');
    await phone.press('Blood pressure');
    await phone.press('Done');
    await phone.press('Share');
    await phone.press('Share with Dr. Rao');
    final view = phone.memory.read(doctorViewsProvider).value!.single;
    expect(view.doctor.name, 'Dr. Amita Rao');
    expect(view.endsAt.difference(view.startedAt), const Duration(hours: 24));
    expect(view.page.measures.map((m) => m.measure), ['fasting_glucose', 'doses_taken']);
    expect(view.page.measures.first.value, 112);
    await phone.press('Stop sharing');
    await phone.press('Stop sharing');
    expect(phone.memory.read(doctorViewsProvider).value, isEmpty);
    expect(find.text('Sharing stopped'), findsOneWidget);
  });

  testWidgets('a share that did not arrive says so and stays open', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/health/for-doctor'));
    await phone.press('Share');
    phone.server.switches.offline = true;
    await phone.press('Share with Dr. Rao');
    expect(find.text('You are offline'), findsOneWidget);
    expect(find.text('Shared now'), findsNothing);
    phone.server.switches.offline = false;
    await phone.press('Share with Dr. Rao');
    expect(find.text('Send the link'), findsOneWidget);
  });
}
