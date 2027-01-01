import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// Waits for an answer that no screen asked for.
Future<T> answerOf<T>(Phone phone, Future<T> call) async {
  late T answer;
  unawaited(call.then((a) => answer = a));
  await phone.wait();
  return answer;
}

void main() {
  setUpAll(loadLetters);
  final mobile = find.byType(EditableText).last;

  /// From Google to the page with the consent.
  Future<Phone> toConsent(WidgetTester tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome/confirm?via=google'), signedIn: false);
    await tester.enterText(mobile, '98765 43210');
    await phone.press('Use this number');
    return phone;
  }

  testWidgets('nothing is ticked beforehand, and no account opens without both consents', (tester) async {
    final phone = await toConsent(tester);
    expect(tester.widgetList<EmdCheck>(find.byType(EmdCheck)).map((c) => c.on), everyElement(isFalse));
    await phone.press('Agree and finish');
    expect(find.text('Tick the first two boxes.'), findsOneWidget);
    await phone.press(RegExp('I agree to this use'));
    await phone.press('Agree and finish');
    expect(find.text('Tick the first two boxes.'), findsOneWidget, reason: 'under 18 nobody goes on alone');
    expect(phone.memory.read(sessionProvider), isNull);
  });

  testWidgets('from Google to Home without any code, and health tips stay off', (tester) async {
    final phone = await toConsent(tester);
    expect(find.bySemanticsLabel('Step 2 of 2'), findsOneWidget);
    await phone.press(RegExp('I am 18 or older'));
    await phone.press(RegExp('I agree to this use'));
    await phone.press('Agree and finish');
    expect(phone.page, 'home');
    expect(phone.memory.read(sessionProvider), isNotNull);
    final person = await answerOf(phone, phone.memory.read(personProvider.future));
    expect(person.phone, '+919876543210');
    final settings = await answerOf(phone, phone.memory.read(settingsProvider.future));
    expect(settings.notifications.healthTips, isFalse);
  });

  testWidgets('a new account holds nothing of anybody else, and keeps the look that was chosen', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome'), signedIn: false);
    phone.memory.read(phoneSettingsProvider.notifier).setLook(LookChoice.dark);
    await phone.press('Create your account');
    await phone.press('Continue with Google');
    await tester.enterText(mobile, '98765 43210');
    await phone.press('Use this number');
    await phone.press(RegExp('I am 18 or older'));
    await phone.press(RegExp('I agree to this use'));
    await phone.press('Agree and finish');
    expect(find.text('Add a medicine'), findsOneWidget);
    for (final list in [takenDosesProvider, readingsProvider, trackPlanProvider, stepsProvider]) {
      expect(phone.memory.read(list), isEmpty, reason: '$list');
    }
    expect(phone.memory.read(stockProvider), isEmpty);
    expect(phone.memory.read(phoneSettingsProvider).look, LookChoice.dark);
    expect(phone.memory.read(phoneSettingsProvider).searches, isEmpty);
    expect(await answerOf(phone, phone.memory.read(medicinesProvider.future)), isEmpty);
    phone.memory.read(phoneSettingsProvider.notifier).setFigure('m');
    tester.element(find.byType(EmdPage)).open('anatomy');
    await phone.wait();
    expect(find.text('No values yet'), findsOneWidget);
    await phone.press('Add a record');
    expect(phone.page, 'upload');
  });

  testWidgets('who has an account finds what is in it, and no form', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome'), signedIn: false);
    await phone.press('I already have an account');
    await phone.press('Continue with Google');
    expect(phone.page, 'home');
    expect(find.text('2 of 7 doses taken'), findsOneWidget);
  });

  testWidgets('a number with a digit missing is found before anything is sent', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome/confirm?via=google'), signedIn: false);
    await tester.enterText(mobile, '9876');
    await phone.press('Use this number');
    expect(find.text('10 digits, like 98765 43210'), findsOneWidget);
  });

  testWidgets('a number that ABHA checked says so', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome'), signedIn: false);
    final abha = phone.memory.read(abhaRepository);
    final check = await answerOf(
      phone,
      abha.startCheck(AbhaCheckGoal.link, AbhaCheckMethod.abhaAddress, 'someone@abdm', consented: true),
    );
    await answerOf(phone, abha.verifyCode(check.id, '123456'));
    tester.element(find.byType(EmdPage)).open('confirm', {'via': 'abha', 'proof': check.id});
    await phone.wait();
    expect(find.text('Checked by ABHA'), findsOneWidget);
    await phone.press('Use this number');
    await phone.press(RegExp('I am 18 or older'));
    await phone.press(RegExp('I agree to this use'));
    await phone.press('Agree and finish');
    expect(phone.page, 'home');
  });

  /// From the first page to the six wells in the sheet.
  Future<Phone> toEmailCode(WidgetTester tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome'), signedIn: false);
    await phone.press('Create your account');
    await phone.press('Continue with Email');
    await tester.enterText(find.byType(EditableText), 'nobody');
    await phone.press('Send the code');
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'someone@example.com');
    await phone.press('Send the code');
    expect(find.text('Enter the 6-digit code'), findsOneWidget);
    return phone;
  }

  Future<void> typeCode(WidgetTester tester, Phone phone, String code) async {
    await tester.enterText(find.byType(EditableText), code);
    await phone.wait();
    await phone.press('Check the code');
  }

  testWidgets('only the right code by email goes on, and a wrong one costs a try', (tester) async {
    final phone = await toEmailCode(tester);
    await typeCode(tester, phone, '111111');
    expect(find.textContaining('2 tries left'), findsOneWidget);
    await phone.press('Change');
    await phone.press('Send the code');
    expect(find.textContaining('2 tries left'), findsOneWidget, reason: 'the last code still works');
    expect(phone.memory.read(sessionProvider), isNull);
    await typeCode(tester, phone, '123456');
    expect(phone.page, 'confirm');
    expect(find.text('Your name and number'), findsOneWidget);
  });

  testWidgets('three wrong codes lock it, and a new one can be asked for after 30 seconds', (tester) async {
    final phone = await toEmailCode(tester);
    for (final wrong in ['111111', '222222', '333333']) {
      await typeCode(tester, phone, wrong);
    }
    expect(find.text('Too many wrong codes. Ask for a new one.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '123456');
    await phone.wait();
    expect(tester.widget<EmdButton>(find.widgetWithText(EmdButton, 'Check the code')).onPressed, isNull);
    phone.clock.skip(const Duration(seconds: 31));
    await phone.wait(const Duration(seconds: 1));
    await phone.press('Send a new code');
    await typeCode(tester, phone, '123456');
    expect(phone.page, 'confirm');
  });

  testWidgets('without a connection it says so, and goes on from there', (tester) async {
    final phone = await openPhone(
      tester,
      const PatientApp(first: '/welcome/confirm?via=apple'),
      signedIn: false,
      change: (s) => s.offline = true,
    );
    expect(find.text('This page needs the internet'), findsOneWidget);
    phone.server.switches.offline = false;
    await phone.press('Try again');
    expect(find.text('Your mobile number'), findsOneWidget);
  });

  testWidgets('the app speaks Hindi at once, also when the server did not hear of it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/language'));
    await phone.press('हिन्दी, Hindi');
    expect(find.text('ऐप अब हिन्दी में है'), findsOneWidget);
    final settings = await answerOf(phone, phone.memory.read(settingsProvider.future));
    expect(settings.language, AppLanguage.hi);
    phone.server.switches.offline = true;
    await phone.press('English');
    expect(find.text('Changed on this phone only'), findsOneWidget);
  });
}
