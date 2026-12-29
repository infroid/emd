import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(loadLetters);
  const share = '/you/family/shares/share-aanya';

  /// The clock of the app looks up once a minute.
  Future<void> later(Phone phone, Duration time) async {
    phone.clock.skip(time);
    await phone.wait(const Duration(minutes: 1));
  }

  testWidgets('own things come first, and each person has one thing to know', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/family'));
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('They look after you'), lessThan(top('People you help')));
    await phone.press('Aanya Patel, Records, until 31 Aug');
    expect(phone.page, 'familyMember');
    await phone.press('Back');
    await phone.press('Meera Patel, Emergency, 42 hours left');
    expect(phone.page, 'emergencyAuth');
  });

  testWidgets('a nominee without a request gets an explanation and nothing to approve', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/family'));
    await tester.ensureVisible(find.text('Nominee for Raj'));
    await phone.wait();
    await phone.press(RegExp('^Nominee for Raj'));
    expect(phone.page, 'family');
    expect(find.text('You never get or see the records'), findsOneWidget);
    expect(find.descendant(of: find.byType(EmdSheet), matching: find.byType(EmdButton)), findsOneWidget);
    await phone.press('Close');
    expect(find.byType(EmdSheet), findsNothing);
  });

  testWidgets('the ABHA of the children is here, not inside the own one', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/family'));
    await tester.ensureVisible(find.text('ABHA for your children'));
    await phone.wait();
    await phone.press(RegExp('^ABHA for your children'));
    expect(phone.page, 'abhaDependents');
  });

  testWidgets('records of someone else are to look at only, and say whose and until when', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: share));
    await phone.press('View Aanya’s records');
    expect(phone.page, 'sharedRecords');
    expect(tester.widgetList<EmdRow>(find.byType(EmdRow)).where((r) => r.onPressed != null), isEmpty);
    expect(find.text('Lipid profile'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await phone.wait();
    expect(find.text('A copy, view only, until 31 Aug').hitTestable(), findsOneWidget);
    await phone.press('Back to your profile');
    expect(phone.page, 'profile');
  });

  testWidgets('once the time is over nothing of the records stays on the screen', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '$share/records'));
    expect(find.text('Lipid profile'), findsOneWidget);
    await later(phone, const Duration(days: 81));
    expect(find.text('Sharing has ended'), findsOneWidget);
    for (final gone in ['Lipid profile', 'Cetirizine 10 mg', 'Aanya’s records']) {
      expect(find.text(gone), findsNothing);
    }
    await phone.press('Back to your profile');
    expect(phone.page, 'profile');
  });

  testWidgets('an ended share can not be opened', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: share));
    await later(phone, const Duration(days: 81));
    expect(find.text('Sharing has ended'), findsOneWidget);
    expect(find.text('View Aanya’s records'), findsNothing);
  });

  testWidgets('without a connection no old record is shown as if it was still shared', (tester) async {
    await openPhone(tester, const PatientApp(first: '$share/records'), change: (s) => s.offline = true);
    expect(find.text('This page needs the internet'), findsOneWidget);
    expect(find.byType(EmdRow), findsNothing);
  });

  testWidgets('the emergency consent says in full what was approved, and shows no record', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/family/emergency/auth1'));
    final consent = phone.memory.read(emergencyAuthorisationProvider('auth1')).value!;
    expect(find.text('The hospital sees them, not you'), findsOneWidget);
    expect(find.text('Opened 3 times'), findsOneWidget);
    await phone.press('What you approved');
    final lines = {for (final l in tester.widget<EmdFactLines>(find.byType(EmdFactLines)).lines) l.name: l.value};
    expect(lines['Goes to'], consent.hospital);
    expect(lines['Asked by'], consent.doctorName);
    expect(lines['Includes'], 'Allergies, current medicines, conditions, emergency summary');
    expect(lines['Records from'], '1 Jan 2024 to 1 Jun 2026');
    expect(lines['Ends'], 'Sun 14 Jun, 7:23 AM');
  });

  testWidgets('the consent ends by itself and says so', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you/family/emergency/auth1'));
    await later(phone, const Duration(hours: 42));
    expect(find.text('hours left'), findsNothing);
    await later(phone, const Duration(hours: 1));
    expect(find.text('Emergency consent has ended'), findsOneWidget);
    expect(find.text('Ended today, 7:23 AM. Only the hospital had access, never you.'), findsOneWidget);
    expect(find.text('You approved it as Meera’s nominee'), findsNothing);
  });
}
