import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/privacy/compliance_controller.dart';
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

  testWidgets('without an ABHA it still says who can see the records', (tester) async {
    await openPhone(tester, const PatientApp(first: '/privacy'), change: (s) => s.noAbha = true);
    expect(find.bySemanticsLabel(RegExp('^Aanya Patel.* can see some of your records')), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });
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
    await phone.press('Delete your account');
    expect(phone.memory.read(sessionProvider), isNotNull, reason: 'offline nothing was deleted');
    phone.server.switches.offline = false;
    await phone.press('Delete your account');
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

  group('your data', () {
    const rights = PatientApp(first: '/privacy/rights');

    testWidgets('a copy that was asked for stands on top with its day, and is not asked for twice', (tester) async {
      final phone = await openPhone(tester, rights);
      await phone.press(RegExp('^Download your data'));
      expect(find.text('Data export'), findsOneWidget);
      expect(find.text('Ref DR-4121'), findsOneWidget);
      await phone.press(RegExp('^Download your data'));
      expect(find.text('Data export'), findsOneWidget);
    });

    testWidgets('offline nothing was asked for', (tester) async {
      final phone = await openPhone(tester, rights);
      phone.server.switches.offline = true;
      await phone.press(RegExp('^Download your data'));
      expect(find.text('You are offline'), findsOneWidget);
      expect(find.text('Data export'), findsNothing);
    });

    testWidgets('a nominee is chosen from the contacts, and removed', (tester) async {
      final phone = await openPhone(tester, rights);
      await phone.press(RegExp('^Nominee: Not chosen'));
      await phone.press(RegExp('^Aanya Patel'));
      await phone.press('Choose Aanya Patel');
      expect(find.bySemanticsLabel(RegExp('^Nominee: Aanya Patel')), findsOneWidget);
      await phone.press(RegExp('^Nominee: Aanya'));
      await phone.press('Remove nominee');
      expect(find.bySemanticsLabel(RegExp('^Nominee: Not chosen')), findsOneWidget);
    });
  });

  group('a complaint', () {
    const complaint = PatientApp(first: '/privacy/complaint');

    testWidgets('needs a topic and words, and gets a reference', (tester) async {
      final phone = await openPhone(tester, complaint);
      final before = phone.server.list('listComplaints').length;
      await phone.press('Write your complaint');
      await phone.press('Send complaint');
      expect(find.text('Write what happened'), findsOneWidget);
      expect(phone.server.list('listComplaints'), hasLength(before));
      await phone.press(RegExp('^What is it about'));
      await phone.press('Your data');
      await tester.enterText(find.byType(EditableText), 'A sample complaint');
      await phone.press('Send complaint');
      expect(find.textContaining('Sent. Reference GR-'), findsOneWidget);
      expect(phone.server.list('listComplaints'), hasLength(before + 1));
    });

    testWidgets('can be read about before sign-in, but not written', (tester) async {
      await openPhone(tester, complaint, signedIn: false);
      expect(find.text('Sign in to write'), findsOneWidget);
    });
  });

  group('an AI assistant', () {
    const assistants = PatientApp(first: '/privacy/ai');

    testWidgets('is stopped at once, and what it read is not taken back', (tester) async {
      final phone = await openPhone(tester, assistants);
      expect(find.text('6 days left'), findsOneWidget);
      expect(find.text('What it has read cannot be taken back'), findsOneWidget);
      await phone.press(RegExp('^Your AI assistant'));
      await phone.press('Stop access');
      expect(find.text('No assistant can read'), findsWidgets);
    });

    testWidgets('reads only what was picked, after its own sign-in', (tester) async {
      final phone = await openPhone(tester, assistants);
      await phone.press('Connect an assistant');
      expect(find.text('Pick at least one'), findsOneWidget, reason: 'nothing is picked beforehand');
      await phone.press('Vaccines');
      await phone.press('Agree, pick the assistant');
      expect(find.text('Waiting for you to sign in to it'), findsOneWidget);
      phone.clock.skip(const Duration(seconds: 11));
      await phone.wait(const Duration(seconds: 11));
      expect(find.text('Waiting for you to sign in to it'), findsNothing);
      expect(phone.memory.read(aiAssistantsProvider).value!.first.recordKinds, [RecordKind.immunization]);
    });
  });

  testWidgets('only rules for people in India are listed, and the full terms open', (tester) async {
    expect({for (final r in rules) r.name}.intersection({'gdpr', 'hipaa', 'soc', 'iso'}), isEmpty);
    final phone = await openPhone(tester, const PatientApp(first: '/privacy/notice?tab=terms'));
    await phone.press('Read the full terms');
    expect((phone.memory.read(phoneToolsProvider) as PretendPhone).done, [contains('would open')]);
  });
}
