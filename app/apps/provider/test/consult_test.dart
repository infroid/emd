import 'package:emd_data/emd_data.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/shared/signed_rx.dart';
import 'package:emd_provider/shared/vitals.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _visit = '/visits/v-sunita', _prescription = '$_visit/prescription';

void main() {
  setUpAll(loadLetters);

  ClinicVisit visit(Phone phone, [String id = 'v-sunita']) => phone.memory.read(clinicVisitProvider(id)).requireValue;
  Future<void> type(WidgetTester tester, int field, String words) =>
      tester.enterText(find.byType(EditableText).at(field), words);

  /// Fills the form of a medicine and saves it.
  Future<void> add(WidgetTester tester, Phone phone, String name) async {
    await phone.press('Add');
    await type(tester, 0, name);
    await type(tester, 1, '500 mg');
    await type(tester, 2, '1');
    await phone.press(RegExp('Of what'));
    await phone.press('Tablet');
    await tester.drag(find.text('Strength'), const Offset(0, -200));
    await phone.wait();
    await phone.press('Morning');
    await tester.drag(find.text('Morning').last, const Offset(0, -300));
    await phone.wait();
    await tester.tap(find.byType(EmdSwitch));
    await phone.press('Add medicine');
  }

  testWidgets('a changed dose has to be confirmed before signing', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _prescription));
    expect(find.text('1 dose changed'), findsOneWidget);
    expect(find.text('Sign'), findsNothing);
    await phone.press('Check Metformin');
    expect(find.text('Was 500, now 1,000 mg daily'), findsWidgets);
    await phone.press('Confirm this dose');
    expect(find.text('Ready for you to sign'), findsOneWidget);
    expect(find.text('Sign'), findsOneWidget);
    expect(visit(phone).signedAt, isNull);
  });

  group('only what was measured today', () {
    testWidgets('an old weight is not on the signed prescription', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: _prescription));
      final keeper = phone.memory.read(vitalsProvider.notifier);
      await phone.answer(
        keeper.change(
          (_) => const {
            'v-sunita': Measured({Vital.weight: 68}),
          },
        ),
      );
      await phone.answer(keeper.save('v-sunita', const {Vital.pulse: 80}, by: 'Rita'));
      await phone.press('Check Metformin');
      await phone.press('Confirm this dose');
      await phone.press('Sign');
      await phone.press(RegExp('^Sign and send'));
      final all = phone.memory.read(signedRxProvider).requireValue.where((r) => r.vitals[Vital.pulse] == 80);
      expect(all.single.vitals, const {Vital.pulse: 80.0});
    });

    testWidgets('a child past the limit for the age is marked', (tester) async {
      await openPhone(tester, const ProviderApp(first: '/visits/v-kavya/vitals'));
      await tester.enterText(find.bySemanticsLabel(RegExp('^Pulse')).first, '190');
      await tester.pumpAndSettle();
      expect(find.text('Past the limit for this age'), findsOneWidget);
    });
  });

  testWidgets('another dose needs another yes', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _prescription));
    await phone.press('Check Metformin');
    await phone.press('Confirm this dose');
    await phone.press(RegExp('^Metformin 500 mg'));
    await phone.press('Change');
    await type(tester, 2, '1,000');
    await phone.press('Save');
    expect(find.text('Enter a number, such as 1 or 0.5'), findsOneWidget, reason: 'a comma could mean two things');
    await type(tester, 2, '2');
    await phone.press('Save');
    expect(find.text('Confirm this dose'), findsOneWidget);
    expect(find.text('Not what the draft said.'), findsOneWidget);
    expect(visit(phone).draft.problems.single.code, DraftProblemCode.changeNotConfirmed);
  });

  testWidgets('an allergy blocks the signature until the medicine is gone', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _prescription));
    await phone.press('Check Metformin');
    await phone.press('Confirm this dose');
    await add(tester, phone, 'Amoxicillin');
    expect(find.text('Sunita is allergic to penicillin'), findsOneWidget);
    await tester.tapAt(const Offset(195, 30));
    await phone.wait();
    expect(find.text('One medicine cannot stay'), findsOneWidget);
    expect(find.text('Sign'), findsNothing);
    expect(find.textContaining('Nothing found'), findsNothing);
    await phone.press('Check Amoxicillin');
    await phone.press('Remove');
    expect(find.text('Ready for you to sign'), findsOneWidget);
  });

  testWidgets('a sulfa medicine is stopped by a sulfa allergy, and given all the same only with a reason', (
    tester,
  ) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-arjun/prescription'));
    await add(tester, phone, 'Cotrimoxazole');
    await phone.press('Ask about allergies');
    await type(tester, 0, 'Sulfa');
    await phone.press('Save');
    expect(find.text('Sign'), findsNothing);
    await phone.press('Check Cotrimoxazole');
    expect(find.text('Arjun is allergic to Sulfa'), findsOneWidget);
    await phone.press('Give it all the same');
    expect(
      tester.widget<EmdButton>(find.widgetWithText(EmdButton, 'Give it all the same').last).onPressed,
      isNull,
      reason: 'not without a reason',
    );
    await phone.press('Took it before without harm');
    await tester.tap(find.text('Give it all the same').last);
    await phone.wait();
    expect(find.text('Given in spite of the allergy'), findsWidgets);
    expect(visit(phone, 'v-arjun').draft.medicines.single.allergyReason, 'Sulfa: Took it before without harm');
    expect(find.text('Sign'), findsOneWidget);
  });

  testWidgets('an allergy that is on no list is said to be not checked, never "no"', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-arjun/prescription'));
    await add(tester, phone, 'Paracetamol');
    await phone.press('Ask about allergies');
    await type(tester, 0, 'Contrast dye');
    await phone.press('Save');
    expect(find.widgetWithText(EmdRow, 'Contrast dye'), findsOneWidget);
    expect(find.text('Not checked'), findsOneWidget);
    expect(find.textContaining('Nothing found'), findsNothing);
    expect(find.text('Sign'), findsNothing);
    await phone.press('Look at what was not checked');
    expect(tester.widget<EmdButton>(find.widgetWithText(EmdButton, 'Continue')).onPressed, isNull);
    await phone.press('I looked at what was not checked');
    await phone.press('Continue');
    expect(find.text('Sign'), findsOneWidget);
  });

  testWidgets('the same medicine twice asks which one stays', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _prescription));
    await phone.press('Check Metformin');
    await phone.press('Confirm this dose');
    await add(tester, phone, 'Metformin');
    await phone.press('Confirm this dose');
    expect(find.text('One medicine is on it twice'), findsWidgets);
    expect(find.text('Sign'), findsNothing);
    await phone.press('Check Metformin');
    expect(find.text('Together 1,500 mg a day'), findsOneWidget);
    await phone.press('Keep both, on purpose');
    expect(find.text('Sign'), findsOneWidget);
  });

  group('a prescription without a name', () {
    const nobody = '/visits/v-walkin/prescription';
    Finder field(String name) => find.descendant(
      of: find.byWidgetPredicate((f) => f is EmdField && f.name == name),
      matching: find.byType(EditableText),
    );

    testWidgets('is not signed before somebody says who it is', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: nobody), size: const Size(390, 1600));
      expect(find.text('Sign'), findsNothing);
      await phone.press('Who is it?');
      await phone.press('Save');
      expect(find.text('Write the name'), findsOneWidget);
      await tester.enterText(field('Name'), 'Ramesh Pawar');
      await tester.enterText(field('Phone number'), '9000077055');
      await tester.enterText(field('Age'), '41');
      await phone.press('Male');
      await phone.press('Save');
      final now = visit(phone, 'v-walkin');
      expect((now.name, now.age, now.sex), ('Ramesh Pawar', 41, PatientSex.male));
      expect(now.patientId, isNotNull, reason: 'the prescription has a file to go to');
      expect(find.text('Who is it?'), findsNothing);
    });

    testWidgets('of somebody on file takes their allergies along', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: nobody));
      await phone.press('Who is it?');
      await tester.enterText(find.bySemanticsLabel('Phone number'), '9000002214');
      await phone.wait();
      await phone.press(RegExp('^Sunita Deshmukh, 52'));
      await phone.press('Save');
      expect(visit(phone, 'v-walkin').allergies.names, ['penicillin']);
    });

    testWidgets('in an emergency says that nobody knows the name, with a guess of the age', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: nobody));
      await phone.press('Who is it?');
      await phone.press('Emergency, nobody knows');
      await phone.press('Unknown man');
      await tester.enterText(find.bySemanticsLabel('About how old?'), '60');
      await phone.wait();
      await phone.press('Save');
      final now = visit(phone, 'v-walkin');
      expect((now.name, now.age, now.patientId), ('Unknown man', 60, null));
    });
  });

  testWidgets('nobody signs medicines before somebody asked about allergies', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-arjun/prescription'));
    await add(tester, phone, 'Paracetamol');
    expect(find.text('Sign'), findsNothing);
    await phone.press('Ask about allergies');
    await phone.press('Save');
    expect(find.text('Enter a medicine, or choose None known'), findsOneWidget, reason: 'an empty field is no answer');
    await phone.press('None known');
    expect(find.text('Sign'), findsOneWidget);
  });

  testWidgets('without a connection nothing is signed, and signing twice sends once', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _prescription));
    await phone.press('Check Metformin');
    await phone.press('Confirm this dose');
    await phone.press('Sign');
    phone.server.switches.offline = true;
    await phone.press('Sign and send to Sunita');
    expect(find.text('Signed'), findsNothing);
    expect(find.text('You are offline'), findsWidgets);

    phone.server.switches.offline = false;
    final sign = find.text('Sign and send to Sunita');
    await tester.tap(sign);
    await tester.tap(sign, warnIfMissed: false);
    await phone.wait();
    expect(find.text('Signed'), findsOneWidget);
    expect(visit(phone).signedAt, isNotNull);
    await phone.press('Next patient');
    final day = phone.memory.read(clinicDayProvider).requireValue;
    expect(day.seen, 7);
    expect(day.queue.map((q) => q.id), isNot(contains('v-sunita')));
  });

  testWidgets('what the doctor did not say is asked for, not filled in', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-arjun/prescription'));
    await phone.press('Add');
    await type(tester, 0, 'Paracetamol');
    await phone.press('Add medicine');
    expect(find.text('Enter the strength'), findsOneWidget);
    expect(find.text('Enter a number, such as 1 or 0.5'), findsOneWidget);
    expect(visit(phone, 'v-arjun').draft.medicines, isEmpty);
  });

  testWidgets('without a yes nothing is recorded', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-arjun'));
    expect(find.text('Not recording'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    await phone.press(RegExp('^Arjun agrees to recording'));
    await phone.press(RegExp('Start'));
    expect(find.text('Listening'), findsOneWidget);
  });

  testWidgets('what was said without a connection is kept and written down later', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _visit));
    expect(find.text('Listening'), findsOneWidget);
    phone.clock.skip(const Duration(seconds: 65));
    phone.server.switches.offline = true;
    await phone.press(RegExp('Pause'));
    expect(find.textContaining('1:05 is not written down yet'), findsOneWidget);
    phone.server.switches.offline = false;
    await phone.press('Try again');
    expect(find.textContaining('not written down yet'), findsNothing);
    expect(visit(phone).recordedSeconds, 134 + 65);
  });

  testWidgets('a recording is only deleted after a second yes, and the draft stays', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _visit));
    await phone.press('Notes');
    await phone.press('Delete the recording');
    await phone.press('Cancel');
    expect(visit(phone).transcript, isNotEmpty);
    await phone.press('Delete the recording');
    await phone.press('Delete');
    final now = visit(phone);
    expect(now.transcript, isEmpty);
    expect(now.recordingConsent!.agreed, isFalse);
    expect(now.draft.medicines, hasLength(3));
  });

  testWidgets('a page that is not shared says so and shows nothing', (tester) async {
    await openPhone(tester, const ProviderApp(first: '/patients/pt-arjun/shared'));
    expect(find.text('This page is not shared'), findsOneWidget);
    expect(find.text('Start the visit'), findsNothing);
  });
}
