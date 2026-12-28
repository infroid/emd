import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

extension on Phone {
  Future<void> pull(Finder to) async {
    await tester.scrollUntilVisible(to, 200, scrollable: find.byType(Scrollable).first);
    await wait();
  }
}

void main() {
  setUpAll(loadLetters);
  Finder ring(String name) => find.bySemanticsLabel(RegExp('^$name.* can see some of your records'));

  testWidgets('stopping all sharing asks first, and says what stays', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/privacy'));
    expect(ring('Dr. Amita Rao'), findsOneWidget);
    await phone.press('Stop all sharing');
    expect(find.text('What was seen or saved stays'), findsOneWidget);
    expect(find.text('Emergency access stays as you set it.'), findsOneWidget);
    await phone.press('Cancel');
    expect(ring('Dr. Amita Rao'), findsOneWidget);
    await phone.press('Stop all sharing');
    await phone.press('Stop all');
    expect(find.text('Nobody can open your records'), findsOneWidget);
    expect(phone.memory.read(aiAssistantsProvider).value, isEmpty, reason: 'an assistant is a share too');
    await phone.press('Receipt');
    expect(phone.page, 'abhaConsent');
  });

  testWidgets('offline and without an answer nothing claims to have ended', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/privacy'));
    phone.server.switches.offline = true;
    await phone.press('Stop all sharing');
    await phone.press('Stop all');
    expect(find.text('You are offline'), findsOneWidget);
    expect(find.text('All shares and consents ended'), findsNothing);
    expect(ring('Dr. Amita Rao'), findsOneWidget);
  });

  testWidgets('a switch moves when the server has kept it, research only after a yes', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/privacy'));
    PrivacySettings kept() => phone.memory.read(settingsProvider).value!.privacy;
    final research = find.byWidgetPredicate((w) => w is EmdSwitch && w.label == 'Anonymous research');
    await phone.pull(research);
    await tester.tap(research);
    await phone.wait();
    await phone.press('Not now');
    expect(kept().research, isFalse);
    phone.server.switches.offline = true;
    await tester.tap(research);
    await phone.wait();
    await phone.press('Join');
    expect(kept().research, isFalse);
    expect(tester.widget<EmdSwitch>(research).on, isFalse, reason: 'it was not kept');
    phone.server.switches.offline = false;
    await tester.tap(research);
    await phone.wait();
    await phone.press('Join');
    expect(kept().research, isTrue);
    expect(kept().sosLocation, isTrue, reason: 'the others stay as they were');
  });

  testWidgets('an account is deleted only after the tick, and the last words name the day', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/privacy'));
    await phone.pull(find.text('Delete account'));
    await phone.press('Delete account');
    await phone.press('Tick the box first');
    expect(phone.memory.read(sessionProvider), isNotNull);
    await phone.press(RegExp('^I understand'));
    phone.server.switches.offline = true;
    await phone.press('Delete my account');
    expect(phone.memory.read(sessionProvider), isNotNull, reason: 'offline nothing was deleted');
    phone.server.switches.offline = false;
    await phone.press('Delete my account');
    expect(phone.memory.read(sessionProvider), isNull);
    expect(phone.memory.read(farewellProvider)?.say, contains('Erased on Fri 26 Jun, reference '));
  });

  testWidgets('a viewer the person does not know is reported, and the access stays open', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/privacy/access'));
    await phone.press(RegExp('^Dr. Amita Rao'));
    await phone.press('Report this');
    expect(find.text('Reported. We look into it'), findsOneWidget);
    expect(find.text('Lipid panel, reported'), findsOneWidget);
    await phone.press('See their access');
    expect(phone.page, 'abhaConsentDetail');
  });

  testWidgets('a guest reads the notice in Hindi, and is not sent to pages of an account', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/privacy/notice'), signedIn: false);
    expect(find.text('Never sold. No ads.'), findsOneWidget);
    expect(find.text('Your data rights'), findsNothing);
    await phone.press('हिन्दी में देखें');
    await phone.press('यह किसे मिलता है');
    expect(find.text('आपातकालीन संपर्क'), findsOneWidget, reason: 'the sheet speaks the language of the page');
    await phone.press('बंद करें');
    await phone.press(RegExp('^पूरी सूचना पढ़ें'));
    expect((phone.memory.read(phoneToolsProvider) as PretendPhone).done.last, contains('files.example.com'));
  });
}
