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

  Future<Phone> toCode(WidgetTester tester) async {
    final phone = await toConsent(tester);
    await phone.press(RegExp('I am 18 or older'));
    await phone.press(RegExp('I agree to this use'));
    await phone.press('Agree, send code');
    return phone;
  }

  Future<void> typeCode(WidgetTester tester, Phone phone, String code) async {
    await tester.enterText(find.byType(EditableText), code);
    await phone.wait();
    await phone.press('Check the code');
  }

  testWidgets('nothing is ticked beforehand, and no code goes out without both consents', (tester) async {
    final phone = await toConsent(tester);
    expect(tester.widgetList<EmdCheck>(find.byType(EmdCheck)).map((c) => c.on), everyElement(isFalse));
    await phone.press('Agree, send code');
    expect(find.text('Tick the first two boxes to go on.'), findsOneWidget);
    await phone.press(RegExp('I agree to this use'));
    await phone.press('Agree, send code');
    expect(find.text('Tick the first two boxes to go on.'), findsOneWidget, reason: 'under 18 nobody goes on alone');
    await phone.press(RegExp('I am 18 or older'));
    await phone.press('Agree, send code');
    expect(find.text('Enter the 6-digit code'), findsOneWidget);
    expect(phone.memory.read(sessionProvider), isNull);
  });

  testWidgets('only the right code opens the account, and health tips stay off', (tester) async {
    final phone = await toCode(tester);
    await typeCode(tester, phone, '111111');
    expect(find.textContaining('2 tries left'), findsOneWidget);
    expect(phone.memory.read(sessionProvider), isNull);
    await typeCode(tester, phone, '123456');
    expect(phone.page, 'home');
    expect(phone.memory.read(sessionProvider), isNotNull);
    final settings = await answerOf(phone, phone.memory.read(settingsProvider.future));
    expect(settings.notifications.healthTips, isFalse);
  });

  testWidgets('three wrong codes lock it, and a new one can be asked for after 30 seconds', (tester) async {
    final phone = await toCode(tester);
    for (final wrong in ['111111', '222222', '333333']) {
      await typeCode(tester, phone, wrong);
    }
    expect(find.text('Too many wrong codes. Ask for a new one.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '123456');
    await phone.wait();
    expect(tester.widget<EmdButton>(find.byType(EmdButton)).onPressed, isNull);
    phone.clock.skip(const Duration(seconds: 31));
    await phone.wait(const Duration(seconds: 1));
    await phone.press('Send a new code');
    await typeCode(tester, phone, '123456');
    expect(phone.page, 'home');
  });

  testWidgets('another number needs its own code', (tester) async {
    final phone = await toCode(tester);
    await phone.press('Change');
    await tester.enterText(mobile, '9876');
    await phone.press('Use this number');
    expect(find.text('10 digits, like 98765 43210'), findsOneWidget);
    await tester.enterText(mobile, '91234 56789');
    await phone.press('Use this number');
    await phone.press('Agree, send code');
    expect(find.textContaining('+91 91234 56789'), findsOneWidget);
  });

  testWidgets('a number that ABHA checked needs no code', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome'), signedIn: false);
    final abha = phone.memory.read(abhaRepository);
    final check = await answerOf(
      phone,
      abha.startCheck(AbhaCheckGoal.link, AbhaCheckMethod.abhaAddress, 'someone@abdm', consented: true),
    );
    await answerOf(phone, abha.verifyCode(check.id, '123456'));
    tester.element(find.byType(EmdPage)).open('confirm', {'via': 'abha', 'proof': check.id});
    await phone.wait();
    await phone.press('Use this number');
    await phone.press(RegExp('I am 18 or older'));
    await phone.press(RegExp('I agree to this use'));
    await phone.press('Agree and finish');
    expect(phone.page, 'home');
  });

  testWidgets('an email link signs nobody in before it was opened, and works once', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome'), signedIn: false);
    await phone.press('I already have an account');
    await phone.press('Continue with Email');
    await tester.enterText(find.byType(EditableText), 'nobody');
    await phone.press('Send the link');
    expect(find.text('Enter a valid email address'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'someone@example.com');
    await phone.press('Send the link');
    expect(find.text('Not signed in yet'), findsOneWidget);
    expect(phone.memory.read(sessionProvider), isNull);
    final token = phone.memory.read(personRepository).mailedToken!;
    await phone.press('Preview');
    await phone.press('Open the link');
    expect(find.text('Your name and number'), findsOneWidget);
    tester.element(find.byType(EmdPage).last).start('splash');
    await phone.wait();
    tester.element(find.byType(EmdPage)).open('confirm', {'via': 'email_link', 'proof': token});
    await phone.wait();
    expect(find.text('You are not signed in'), findsOneWidget);
  });

  testWidgets('without a connection it says so, and goes on from there', (tester) async {
    final phone = await openPhone(
      tester,
      const PatientApp(first: '/welcome/confirm?via=apple'),
      signedIn: false,
      change: (s) => s.offline = true,
    );
    expect(find.text('You are offline'), findsOneWidget);
    phone.server.switches.offline = false;
    await phone.press('Try again');
    expect(find.text('Your mobile number'), findsOneWidget);
  });

  testWidgets('the app speaks Hindi at once, also when the server did not hear of it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/language'));
    await phone.press('हिन्दी, Hindi');
    expect(find.text('आपकी भाषा'), findsOneWidget);
    final settings = await answerOf(phone, phone.memory.read(settingsProvider.future));
    expect(settings.language, AppLanguage.hi);
    phone.server.switches.offline = true;
    await phone.press('English');
    expect(find.text('Your language'), findsOneWidget);
    expect(find.text('Changed on this phone only'), findsOneWidget);
  });
}
