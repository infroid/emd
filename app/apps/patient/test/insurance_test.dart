import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/insurance/insurance_controller.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(loadLetters);
  List<Claim> claims(Phone phone) => phone.memory.read(claimsProvider).value!;
  Claim first(Phone phone) => claims(phone).first;

  test('a sum in rupees becomes paise, and nothing else does', () {
    expect(paiseOf('4,850'), 485000);
    expect(paiseOf('₹1 200.5'), 120050);
    expect(paiseOf('0.05'), 5);
    for (final wrong in ['', '0', '12.345', '-5', 'ten', '1.2.3']) {
      expect(paiseOf(wrong), isNull, reason: wrong);
    }
  });

  testWidgets('the cover is rounded for the eye and exact for a screen reader', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/insurance'));
    expect(find.text('₹3.2'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('₹3,20,000 of ₹5,00,000 cover left')), findsOneWidget);
    expect(find.text('1 needs you'), findsOneWidget);
    await phone.press('Show your card');
    expect(find.bySemanticsLabel('Member number SH-2291-4408'), findsOneWidget);
  });

  testWidgets('the insurer gets a document only after Send', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/claims'));
    expect(find.text('The insurer asks for the prescription'), findsOneWidget);
    await phone.press('Upload the document');
    await phone.press('Add the document');
    await phone.press('Choose a file');
    expect(find.textContaining('gets this one file, for this claim only'), findsOneWidget);
    expect(first(phone).needsYou, isTrue);
    await phone.press(RegExp('^Send to'));
    expect(first(phone).needsYou, isFalse);
    expect(find.text('Nothing needed from you'), findsOneWidget);
  });

  testWidgets('without a connection the document is not called sent, and the file stays', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/claims'));
    await phone.press('Upload the document');
    await phone.press('Add the document');
    await phone.press('Choose a file');
    phone.server.switches.offline = true;
    await phone.press(RegExp('^Send to'));
    expect(find.text('You are offline'), findsWidgets);
    expect(find.textContaining('Sent to'), findsNothing);
    phone.server.switches.offline = false;
    await phone.press(RegExp('^Send to'));
    expect(first(phone).needsYou, isFalse);
  });

  testWidgets('cashless is asked for once for a hospital and a day', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/claims'));
    Future<void> askFor(String treatment) async {
      await phone.press('Start a claim');
      await phone.press(RegExp('^Family Cover Plus'));
      await phone.press(RegExp('No, ask for cashless'));
      await phone.press(RegExp('^Send to'));
      expect(find.text('Choose the hospital'), findsOneWidget);
      await phone.press(RegExp('^Hospital'));
      await phone.press('Lakeside Hospital');
      await tester.enterText(find.byType(EditableText), treatment);
      await phone.press(RegExp('^First day of the stay'));
      await phone.press('Set');
      await phone.press(RegExp('^Send to'));
    }

    await askFor('Cataract surgery');
    expect((first(phone).title, first(phone).kind), ('Cataract surgery', ClaimKind.cashless));
    await phone.wait(const Duration(seconds: 6)); // the message at the top lies over the key
    await askFor('Cataract surgery');
    expect(find.text('You already asked for this hospital and day'), findsOneWidget);
    expect(claims(phone), hasLength(4));
  });

  testWidgets('money back needs what it was for, who was paid, the total and a bill', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/claims'));
    await phone.press('Start a claim');
    await phone.press(RegExp('^Family Cover Plus'));
    await phone.press(RegExp('Yes, pay me back'));
    await phone.press(RegExp('^Send to'));
    expect(find.text('Add at least one bill'), findsOneWidget);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'Eye test');
    await tester.enterText(fields.at(1), 'Sample Clinic');
    await tester.enterText(fields.at(2), '1,250.50');
    await phone.wait();
    await phone.press('Add a bill');
    await phone.press('Choose a file');
    await phone.press(RegExp('^Send to'));
    expect((first(phone).title, first(phone).amountPaise), ('Eye test', 125050));
  });

  testWidgets('a policy that has ended says so, and takes no claim', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/insurance'));
    phone.clock.skip(const Duration(days: 300));
    await phone.wait(const Duration(minutes: 2));
    expect(find.textContaining('This policy ended on'), findsWidgets);
    await phone.press(RegExp('^Claims'));
    await phone.press('Start a claim');
    expect(find.text('This policy is not in force'), findsOneWidget);
  });
}
