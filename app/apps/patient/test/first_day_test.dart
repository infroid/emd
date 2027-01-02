import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';

void main() {
  testWidgets('a new account is asked for one thing: a medicine, typed in or from a photo', (tester) async {
    final phone = await openPhone(tester, const PatientApp(), change: (s) => s.empty = true);
    expect(find.text('Add a medicine'), findsOneWidget);
    expect(find.bySemanticsLabel('Photo of a prescription'), findsOneWidget);
    expect(
      find.byType(EmdMiniDial),
      findsNothing,
      reason: 'the keys beside the body come when there is something in them',
    );
    expect(find.text('Next steps'), findsNothing);
    expect(find.text('Everything in the app'), findsOneWidget, reason: 'but the menu is there from the first day');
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
    Future<void> notNow() async {
      await tester.ensureVisible(find.text('Not now'));
      await tester.pump();
      await phone.press('Not now');
    }

    expect(find.text('Add an emergency contact'), findsOneWidget);
    expect(find.text('Fill in your Medical ID'), findsNothing);
    await notNow();
    expect(find.text('Add an emergency contact'), findsNothing);
    expect(find.text('Fill in your Medical ID'), findsOneWidget);
    await notNow();
    expect(find.text('Not now'), findsNothing);
  });

  testWidgets('You shows all six keys at once, and names only what an emergency would miss', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/you'), change: (s) => s.empty = true);
    for (final key in ['Medical ID', 'ABHA', 'Contacts', 'Insurance', 'My doctor', 'Family']) {
      expect(find.text(key), findsOneWidget);
    }
    expect(find.text('Not chosen'), findsNothing, reason: 'it is spoken, and the page behind says it');
    await phone.press('My doctor, Not chosen');
    expect(phone.page, 'pcpPicker');
  });

  testWidgets('the language is chosen before anything else', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/welcome'), signedIn: false);
    await phone.press('हिन्दी');
    expect(find.text('Create your account'), findsNothing);
    await phone.press('English');
    expect(find.text('Create your account'), findsOneWidget);
  });
}
