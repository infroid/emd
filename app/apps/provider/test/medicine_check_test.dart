import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/shared/signed_rx.dart';
import 'package:emd_provider/shared/vitals.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// Before a medicine is signed the app says what it found, and as clearly what it does not know. In a visit, in a correction and on a ward.
void main() {
  setUpAll(loadLetters);

  Finder has(Pattern words) => find.textContaining(words, findRichText: true);
  ClinicVisit visit(Phone phone, String id) => phone.memory.read(clinicVisitProvider(id)).requireValue;

  /// Fills the form of a medicine and saves it.
  Future<void> add(
    WidgetTester tester,
    Phone phone,
    String name, {
    String strength = '500 mg',
    String amount = '1',
    List<String> times = const ['Morning'],
    String on = 'Add',
    String save = 'Add medicine',
  }) async {
    Future<void> type(String label, String words) async {
      await tester.enterText(find.bySemanticsLabel(label).last, words);
      await phone.wait();
    }

    await phone.press(on);
    await type('Medicine', name);
    await type('Strength', strength);
    await type('How much each time', amount);
    await phone.press(RegExp('Of what'));
    await phone.press('Tablet');
    await tester.drag(find.text('Strength'), const Offset(0, -200));
    await phone.wait();
    for (final t in times) {
      await phone.press(t);
    }
    await tester.drag(find.text('Morning').last, const Offset(0, -300));
    await phone.wait();
    await tester.tap(find.byType(EmdSwitch));
    await phone.press(save);
  }

  Future<void> confirmFirst(Phone phone) async {
    await phone.press('Check Metformin');
    await phone.press('Confirm this dose');
  }

  group('a visit', () {
    const sunita = '/visits/v-sunita/prescription';

    testWidgets('a name on no list is not called fine: it is not checked until somebody says what is inside', (
      tester,
    ) async {
      final phone = await openPhone(tester, const ProviderApp(first: sunita));
      await confirmFirst(phone);
      expect(has('Nothing found for penicillin'), findsOne);
      await add(tester, phone, 'Mox 500');
      expect(has('Name not known, not checked'), findsWidgets);
      await tester.enterText(find.bySemanticsLabel('What is inside?'), 'amoxicillin');
      await phone.wait();
      await phone.press('Check it');
      expect(find.text('Sunita is allergic to penicillin'), findsOneWidget);
      await tester.tapAt(const Offset(195, 30));
      await phone.wait();
      expect(has('Nothing found'), findsNothing);
      expect(find.text('Sign'), findsNothing);
      expect(visit(phone, 'v-sunita').draft.medicines.last.medicine.name, 'Mox 500 (amoxicillin)');
    });

    testWidgets('a name that nobody knows is signed only after the doctor looked', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: sunita));
      await confirmFirst(phone);
      await add(tester, phone, 'Zzqx 20');
      await tester.tapAt(const Offset(195, 30));
      await phone.wait();
      expect(find.text('One name is not known'), findsOneWidget);
      expect(has('Nothing found'), findsNothing);
      expect(find.text('Sign'), findsNothing);
      await phone.press('Check Zzqx 20');
      await phone.press('Look at what was not checked');
      await phone.press('I looked at what was not checked');
      await phone.press('Continue');
    });

    testWidgets('a dose over the limit needs a reason, and the reason stays', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: sunita));
      await confirmFirst(phone);
      await add(
        tester,
        phone,
        'Paracetamol',
        strength: '6500 mg',
        amount: '4',
        times: ['Morning', 'Midday', 'Evening', 'Night'],
      );
      expect(has('1,04,000 mg a day, the most is 4,000 mg'), findsWidgets);
      await tester.tapAt(const Offset(195, 30));
      await phone.wait();
      expect(find.text('One dose is too high'), findsOneWidget);
      expect(find.text('Sign'), findsNothing);
      await phone.press('Check Paracetamol');
      expect(find.text('Done'), findsNothing);
      await phone.press('Give it all the same');
      await phone.press('A specialist asked for it');
      await tester.tap(find.text('Give it all the same').last);
      await phone.wait();
      expect(visit(phone, 'v-sunita').draft.medicines.last.doseReason, 'A specialist asked for it');
      await phone.press('Sign');
      expect(has('A specialist asked for it'), findsWidgets);
    });

    testWidgets('a dose without a limit is said to be not checked, also in the sheet that is signed', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: sunita));
      await confirmFirst(phone);
      await add(tester, phone, 'Atorvastatin', strength: '10 mg');
      expect(has(RegExp('dose of Atorvastatin', caseSensitive: false)), findsOne);
      await phone.press('Sign');
      expect(has(RegExp('dose of Atorvastatin', caseSensitive: false)), findsWidgets);
    });

    testWidgets('for a child the line says how much it is for each kg', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-kavya/prescription'));
      await add(tester, phone, 'Paracetamol', strength: '250 mg', times: ['Morning', 'Midday', 'Night']);
      expect(has('31 mg for each kg a day, the most is 60'), findsWidgets);
    });

    testWidgets('a weight from before today does not count for a dose', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: '/visits/v-kavya/prescription'));
      final keeper = phone.memory.read(vitalsProvider.notifier);
      await phone.answer(
        keeper.change(
          (_) => const {
            'v-kavya': Measured({Vital.weight: 9.1}),
          },
        ),
      );
      await phone.answer(keeper.save('v-kavya', const {Vital.heat: 38.2}, by: 'Rita'));
      await add(tester, phone, 'Paracetamol', strength: '250 mg', times: ['Morning', 'Midday', 'Night']);
      expect(has('for each kg a day'), findsNothing);
    });
  });

  group('a correction', () {
    const correct = '/prescriptions/rx-sunita/correct';
    SignedRx signed(Phone phone) =>
        phone.memory.read(signedRxProvider).requireValue.firstWhere((r) => r.id == 'rx-sunita');
    Future<void> write(WidgetTester tester, Phone phone, String row, String words) async {
      await tester.ensureVisible(find.text(row).last);
      await phone.wait();
      await phone.press(RegExp('^$row'));
      await tester.enterText(find.byType(EditableText).last, words);
      await phone.press('Save');
    }

    Future<void> sign(WidgetTester tester, Phone phone, String why) async {
      await tester.ensureVisible(find.text(why).first);
      await phone.wait();
      await phone.press(why);
      await phone.press('Sign version 2');
      await tester.tap(find.text('Sign version 2').last);
      await phone.wait();
    }

    testWidgets('asks what is inside a name that nobody knows, and stops an allergy', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: correct));
      await add(tester, phone, 'Mox 500', on: 'Add a medicine', save: 'Save');
      expect(find.text('What is inside Mox 500?'), findsOneWidget);
      await tester.enterText(find.bySemanticsLabel('What is inside?'), 'amoxicillin');
      await phone.wait();
      await phone.press('Check it');
      expect(has('penicillin allergy'), findsOne);
      expect(signed(phone).versions, hasLength(1));
    });

    testWidgets('asks before a medicine is on it twice, and why a dose is over the limit', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: correct));
      await add(tester, phone, 'Metformin', strength: '1000 mg', amount: '3', on: 'Add a medicine', save: 'Save');
      expect(has('Metformin is on it twice'), findsOne);
      await phone.press('Keep both');
      expect(has('3,500 mg a day, the most is 2,500 mg'), findsWidgets);
      await phone.press('For a few days only');
      await phone.press('Give it all the same');
      await sign(tester, phone, 'Medicine');
      expect(signed(phone).now.inSpite, {'Metformin': 'For a few days only'});
    });

    testWidgets('changes the diagnosis, the tests, the advice and the next visit too', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: correct));
      await write(tester, phone, 'Diagnosis', 'Type 2 diabetes, with nerve pain\nHypertension');
      await write(tester, phone, 'Tests', 'HbA1c');
      await write(tester, phone, 'Advice', 'Look at the feet each day');
      await write(tester, phone, 'Next visit', '14');
      await sign(tester, phone, 'Other');
      final now = signed(phone).now;
      expect([for (final d in now.diagnoses) d.name], ['Type 2 diabetes, with nerve pain', 'Hypertension']);
      expect(now.tests, ['HbA1c']);
      expect(now.advice, 'Look at the feet each day');
      expect(now.nextVisit, DateTime.utc(2026, 6, 26).indiaDay);
    });

    testWidgets('leaves the day of the next visit as it was', (tester) async {
      final phone = await openPhone(tester, const ProviderApp(first: correct)), was = signed(phone).now.nextVisit;
      await write(tester, phone, 'Advice', 'Walk each day');
      await sign(tester, phone, 'Other');
      expect(signed(phone).now.nextVisit, was);
    });
  });
}
