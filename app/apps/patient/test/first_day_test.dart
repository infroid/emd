import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a new account is asked for one thing: a medicine, typed in or from a photo', (tester) async {
    final phone = await openPhone(tester, const PatientApp(), change: (s) => s.empty = true);
    expect(find.text('Add a medicine'), findsOneWidget);
    expect(find.text('Photo of a prescription'), findsOneWidget);
    for (final later in ['Your health', 'Blood pressure', 'Next']) {
      expect(find.text(later), findsNothing, reason: '$later comes when there is something in it');
    }
    expect(find.bySemanticsLabel('Notifications'), findsOneWidget, reason: 'and nothing is new');
    await phone.press('Add a medicine');
    expect(phone.page, 'rxNew');
  });

  testWidgets('after a visit the first thing is its prescription, and then the doses that are still to come', (
    tester,
  ) async {
    final phone = await openPhone(
      tester,
      const PatientApp(),
      change: (s) => s
        ..empty = true
        ..fromClinic = true,
    );
    await phone.press(RegExp('^Today’s prescription, Dr. Rina Desai, 1 medicine'));
    expect(phone.page, 'apptDetail');
    await phone.press('Back');
    expect(
      find.text('0 of 1 doses taken'),
      findsOneWidget,
      reason: 'the dose of this morning was due before the visit',
    );
    expect(find.textContaining('late'), findsNothing);
  });

  testWidgets('with a medicine there is one next step at a time, and "Not now" ends it', (tester) async {
    final phone = await openPhone(
      tester,
      const PatientApp(),
      change: (s) => s
        ..empty = true
        ..fromClinic = true,
    );
    phone.memory.read(phoneSettingsProvider.notifier).openedVisit('3');
    await phone.wait();
    expect(find.text('Add an emergency contact'), findsOneWidget);
    expect(find.text('Fill in your Medical ID'), findsNothing);
    await phone.press('Not now');
    expect(find.text('Add an emergency contact'), findsNothing);
    expect(find.text('Fill in your Medical ID'), findsOneWidget);
    await phone.press('Not now');
    expect(find.text('Next'), findsNothing);
  });

  testWidgets('You shows what an emergency needs, the rest that is empty waits behind one line', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you'), change: (s) => s.empty = true);
    expect(find.text('Medical ID'), findsOneWidget);
    expect(find.text('Insurance'), findsNothing);
    await phone.press('ABHA, Insurance, Main doctor');
    expect(find.text('Insurance'), findsOneWidget);
  });

  testWidgets('the language is chosen before anything else', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome'), signedIn: false);
    await phone.press('हिन्दी');
    expect(find.text('Create your account'), findsNothing);
    await phone.press('English');
    expect(find.text('Create your account'), findsOneWidget);
  });
}
