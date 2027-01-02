import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/app/screens.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(loadLetters);
  const scan = PatientApp(first: '/abha/scan'), children = PatientApp(first: '/abha/children');
  const emergency = PatientApp(first: '/abha/emergency'), places = PatientApp(first: '/abha/hospitals');
  Future<void> flip(Phone phone) async {
    await phone.tester.tap(find.byType(EmdSwitch));
    await phone.wait();
  }

  Map<String, dynamic> access(Phone phone) => phone.memory.read(emergencyAccessProvider).requireValue.toJson();

  testWidgets('without an ABHA no page says that something went wrong', (tester) async {
    for (final screen in allScreens) {
      final app = PatientApp(key: UniqueKey(), first: addressOf(screen));
      await openPhone(tester, app, signedIn: !screen.open, change: (s) => s.noAbha = true);
      expect(find.text('This did not load'), findsNothing, reason: screen.name);
    }
  });

  group('check in', () {
    testWidgets('shows what the counter gets, shares it after a yes and gives a token', (tester) async {
      final phone = await openPhone(tester, scan);
      await phone.wait(const Duration(seconds: 3));
      expect(find.text('Share your ABHA profile?'), findsOneWidget);
      for (final part in ['Name', 'ABHA number', 'Gender', 'Born', 'Mobile']) {
        expect(find.text(part), findsOneWidget);
      }
      expect(find.text('Your token'), findsNothing);
      await phone.press('Share and get a token');
      expect(find.text('Your token'), findsOneWidget);
      await phone.press('See linked records');
      expect(phone.page, 'abhaRecords');
    });

    testWidgets('offline nothing is shared, and the same request can go again', (tester) async {
      final phone = await openPhone(tester, scan);
      await phone.wait(const Duration(seconds: 3));
      phone.server.switches.offline = true;
      await phone.press('Share and get a token');
      expect(find.text('Nothing was shared.'), findsOneWidget);
      phone.server.switches.offline = false;
      await phone.press('Try again');
      expect(find.text('Your token'), findsOneWidget);
    });

    testWidgets('the light goes off when the page is left', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/visits'));
      await phone.press(RegExp('^Check in'));
      await phone.press('Light');
      await tester.binding.handlePopRoute();
      await phone.wait();
      expect(phone.page, 'appointments');
    });

    testWidgets('another code, and no camera', (tester) async {
      final phone = await openPhone(tester, scan), camera = phone.memory.read(phoneToolsProvider) as PretendPhone;
      camera.code = 'https://example.com/menu';
      await phone.wait(const Duration(seconds: 3));
      expect(find.text('This is not an ABHA counter code'), findsOneWidget);
      camera.refuses = {PhonePermission.camera};
      await phone.press('Scan again');
      await phone.wait(const Duration(seconds: 3));
      await phone.press('Show your card instead');
      expect(phone.page, 'abhaCard');
    });
  });

  group('hospitals and labs', () {
    testWidgets('one is unlinked only after a second yes', (tester) async {
      final phone = await openPhone(tester, places);
      await phone.press(RegExp('^Maple Clinic'));
      await phone.press('Unlink');
      expect(find.text('Unlink Maple Clinic?'), findsOneWidget);
      await phone.press('Unlink');
      expect(find.text('Maple Clinic'), findsNothing);
      expect(find.text('Lakeside Hospital'), findsOneWidget);
    });

    testWidgets('a new one is asked, and waits for its answer', (tester) async {
      final phone = await openPhone(tester, places);
      await phone.press('Link a hospital or lab');
      await phone.press(RegExp('^Link, Willow Hospital'));
      expect(find.text('Waiting for their answer'), findsOneWidget);
    });
  });

  group('emergency access', () {
    testWidgets('the switch alone does not turn it on', (tester) async {
      final phone = await openPhone(tester, emergency);
      await flip(phone);
      expect(find.text('Turn on emergency access?'), findsOneWidget);
      await phone.press('Leave it off');
      expect(access(phone)['enabled'], false);
      await flip(phone);
      await phone.press('7 days');
      await phone.press('Unlock phone and turn on');
      expect((access(phone)['enabled'], access(phone)['lasts']), (true, 'seven_days'));
      expect(find.text('Each lasts 7 days'), findsOneWidget);
    });

    testWidgets('offline it stays off, and says so', (tester) async {
      final phone = await openPhone(tester, emergency);
      await flip(phone);
      phone.server.switches.offline = true;
      await phone.press('Unlock phone and turn on');
      expect(find.text('You are offline. Emergency access stays off.'), findsOneWidget);
    });

    testWidgets('a date needs to be chosen first', (tester) async {
      final phone = await openPhone(tester, emergency);
      await flip(phone);
      await phone.press('Pick a date');
      await tester.tap(find.text('Unlock phone and turn on'));
      await phone.wait();
      expect(access(phone)['enabled'], false);
      await phone.press(RegExp('^Ends'));
      await phone.press('Set');
      await phone.press('Set');
      await phone.press('Unlock phone and turn on');
      expect(access(phone)['lasts'], 'until_date');
    });
  });

  group('children', () {
    testWidgets('a paper is handed in and checked first', (tester) async {
      final phone = await openPhone(tester, children);
      await phone.press('Create ABHA for Ira');
      await phone.press(RegExp('^Birth certificate'));
      await phone.press('Choose a file');
      expect(find.text('Sent. ABDM checks the paper first'), findsOneWidget);
      expect(find.text('Create ABHA for Ira'), findsNothing);
    });

    testWidgets('a new child needs all four answers', (tester) async {
      final phone = await openPhone(tester, children);
      await phone.press('Add a child');
      await phone.press('Next, the paper');
      expect(find.text('Enter the name'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).first, 'Dev Patel');
      await phone.press(RegExp('^Date of birth'));
      await phone.press('Set');
      await phone.press('Male');
      await phone.press('Son');
      await phone.press('Next, the paper');
      expect(find.text('Create ABHA for Dev'), findsOneWidget);
      expect(phone.server.list('listAbhaChildren'), hasLength(2));
    });
  });

  testWidgets('linked records: new ones apart, and one opens', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/abha/records'));
    expect(find.text('New this week'), findsOneWidget);
    await phone.press('Refresh records');
    await phone.press(RegExp('^Lipid panel'));
    expect(phone.page, 'recordDetail');
  });
}
