import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_provider/shared/stays.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// One record for each patient: the visit, the file, the reports and the refills all speak of the same person, and say the same.
extension on Phone {
  /// Goes to a page as a link does.
  Future<void> open(String page, [Map<String, String> what = const {}]) async {
    tester.element(find.byType(EmdPage).last).open(page, what);
    await wait();
  }

  Future<void> scrollTo(Pattern words) async {
    await tester.scrollUntilVisible(
      find.textContaining(words, findRichText: true).first,
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await wait();
  }

  bool enabled(String button) =>
      tester
          .widget<EmdButton>(find.ancestor(of: find.text(button), matching: find.byType(EmdButton)).first)
          .onPressed !=
      null;
}

void main() {
  setUpAll(loadLetters);

  Finder has(Pattern words) => find.textContaining(words, findRichText: true);

  /// Writes somebody new into the list of patients.
  Future<void> addPatient(WidgetTester tester, Phone phone, String name, String age, {String on = '9000077001'}) async {
    await phone.press('Add a patient');
    await tester.enterText(find.bySemanticsLabel('Name'), name);
    await tester.enterText(find.bySemanticsLabel('Phone number'), on);
    await tester.enterText(find.bySemanticsLabel('Age'), age);
    await phone.press('Female');
    await phone.press('Save');
  }

  group('the right patient', () {
    testWidgets('two people with one name have two visits', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/patients'));
      await addPatient(tester, phone, 'Sunita Deshmukh', '30');
      expect(phone.page, 'dxPatient');
      expect(has('Sunita Deshmukh, 30'), findsOne);
      expect(find.text('Start the visit'), findsNothing, reason: 'the visit in the queue is of the other one, 52');
      await phone.press('Put Sunita in the queue');
      await phone.press('Start the visit');
      expect(has('Allergies not recorded'), findsOne);
    });

    testWidgets('a family on one phone has a file for each', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/patients'));
      await addPatient(tester, phone, 'Lata Shinde', '40');
      await phone.press('Ask');
      await tester.enterText(find.byType(EditableText).last, 'Penicillin');
      await phone.press('Save');
      await tester.pump(const Duration(seconds: 6)); // what was saved is said at the top, over the page
      await phone.open('dxPatients');
      await addPatient(tester, phone, 'Omkar Shinde', '42');
      expect(find.text('Same person, or family?'), findsOne);
      await phone.press('Save');
      await phone.press(RegExp('^Somebody else'));
      await phone.press('Save');
      expect(has('Omkar Shinde, 42'), findsOne);
      await phone.open('dxPatients');
      await phone.press(RegExp('^Lata Shinde, 40'));
      expect(has('Penicillin allergy'), findsOne);
    });

    testWidgets('the same person on a known number opens their file', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/patients'));
      await addPatient(tester, phone, 'Meena J', '45', on: '90000 01288');
      await phone.press(RegExp('^Meena Joshi, 45'));
      await phone.press('Save');
      expect(phone.page, 'dxPatient');
      expect(has('Thyroid'), findsWidgets);
    });
  });

  group('the file and the visit agree', () {
    testWidgets('somebody from the file starts the visit with what is known', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/patients/meena'));
      expect(has('No known allergies'), findsOne);
      await phone.press('Put Meena in the queue');
      await phone.press('Start the visit');
      expect(has('No known allergies'), findsOne);
      await phone.press('Vitals and history');
      expect(has('Levothyroxine 50 mcg'), findsOne);
      expect(has('Thyroid'), findsOne);
    });

    testWidgets('an allergy that is taken away in the visit is gone from the file', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-sunita'));
      await phone.press(RegExp('^Penicillin allergy'));
      await phone.press('None known');
      await phone.press('Remove');
      await phone.open('dxPatient', {'id': 'sunita'});
      expect(has('Penicillin'), findsNothing);
      expect(has('No known allergies'), findsWidgets);
    });

    testWidgets('an allergy that is written into the file shows in the visit of today', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/patients/arjun'));
      await phone.press('Ask');
      await tester.enterText(find.byType(EditableText).last, 'Sulfa');
      await phone.press('Save');
      await phone.press('Start the visit');
      expect(has('Sulfa allergy'), findsWidgets);
    });
  });

  testWidgets('a signed prescription is on top of the file, and in the list of today', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-sunita/prescription'));
    await phone.press('Check Metformin');
    await phone.press('Confirm this dose');
    await phone.press('Sign');
    await phone.press('Sign and send to Sunita');
    await phone.press('Next patient');
    expect(phone.page, 'dxToday');
    await phone.scrollTo('Seen today');
    await phone.press(RegExp('^Seen today'));
    await phone.press(RegExp('^Sunita Deshmukh'));
    expect(phone.page, 'dxSigned');
    expect(find.text('Correct it'), findsOne);
    await phone.press(RegExp('^Sunita Deshmukh, 52'));
    expect(phone.page, 'dxPatient');
    expect(has('morning, night'), findsOne, reason: 'twice a day since today');
    expect(has('Glimepiride 1 mg'), findsOne);
  });

  testWidgets('a medicine that is taken off the prescription is not taken any more', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-sunita/prescription'));
    await phone.press(RegExp('^Telmisartan 40 mg'));
    await phone.press('Remove');
    await phone.press('Check Metformin');
    await phone.press('Confirm this dose');
    await phone.press('Sign');
    expect(find.text('Stops'), findsOne);
    await phone.press('Sign and send to Sunita');
    await phone.open('dxPatient', {'id': 'sunita'});
    expect(has('Glimepiride 1 mg'), findsOne);
    expect(has('Telmisartan'), findsNothing);
  });

  testWidgets('a medicine that a correction takes off is not taken any more', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-sunita/prescription'));
    await phone.press('Check Metformin');
    await phone.press('Confirm this dose');
    await phone.press('Sign');
    await phone.press('Sign and send to Sunita');
    await phone.open('dxCorrect', {'id': 'v-sunita'});
    await phone.press('Medicine');
    await phone.press(RegExp('^Telmisartan 40 mg'));
    await phone.press('Remove');
    await phone.press('Sign version 2');
    await tester.tap(find.text('Sign version 2').last);
    await phone.wait();
    await phone.open('dxPatient', {'id': 'sunita'});
    expect(has('Glimepiride 1 mg'), findsOne);
    expect(has('Telmisartan'), findsNothing);
  });

  testWidgets('a patient who moves to another bed stays on the round', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/round', role: StaffRole.consultant));
    await phone.answer(phone.memory.read(roundProvider.notifier).move('307', '311'));
    await phone.wait();
    expect(phone.page, 'dxRound');
    expect(has('311'), findsWidgets);
    expect(has('307'), findsNothing);
  });

  testWidgets('a report that was read is in the file, with who and when', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/reports?id=r2', role: StaffRole.doctor));
    await phone.press('Tell the patient');
    await phone.open('dxPatient', {'id': 'sunita'});
    await phone.scrollTo('Sugar, HbA1c');
    await phone.press(RegExp('^Sugar, HbA1c'));
    expect(has('8.1'), findsWidgets);
    expect(has('Dr. Meera Nair'), findsWidgets);
    expect(has('1:05 PM'), findsWidgets);
  });

  group('a dangerous value', () {
    testWidgets('shows in the visit and in the file until it is answered', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-rohit'));
      expect(has('Potassium 6.2'), findsOne);
      await phone.open('dxPatient', {'id': 'rohit'});
      expect(has('Potassium 6.2'), findsWidgets);
      await phone.press('Act');
      expect(phone.page, 'dxDanger');
    });

    testWidgets('a medicine that was stopped because of it is not taken any more', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/reports/r1/done'));
      await phone.press('Stopped a medicine');
      expect(phone.enabled('Close it'), isFalse, reason: 'which one?');
      await phone.press(RegExp('^Ramipril 5 mg'));
      await phone.press('Close it');
      await phone.open('dxPatient', {'id': 'rohit'});
      expect(has('Furosemide 40 mg'), findsOne);
      expect(has('Ramipril 5 mg'), findsNothing);
    });

    testWidgets('a refill shows it, and a medicine that is not in the file asks first', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
      await phone.press(RegExp('^Routine'));
      await phone.press(RegExp('^Refill requests'));
      expect(has('Potassium 6.2'), findsOne);
      await phone.press(RegExp('^Telmisartan 40 mg'));
      expect(find.text('Not in the file of Rohit'), findsOne);
      Future<int> open() async =>
          (await phone.memory.read(followUpsProvider.future)).refillRequests.where((r) => r.approvedAt == null).length;
      expect(await open(), 2);
    });
  });
}
