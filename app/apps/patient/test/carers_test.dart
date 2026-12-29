import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// Looking after somebody, and being looked after.
void main() {
  setUpAll(loadLetters);

  Future<void> show(WidgetTester tester, Phone phone, String text) async {
    await tester.ensureVisible(find.text(text));
    await phone.wait();
  }

  /// The other side answers within a minute, and then the page asks again.
  Future<void> later(Phone phone) async {
    phone.clock.skip(const Duration(minutes: 1));
    await phone.wait(const Duration(seconds: 61));
    await phone.wait();
  }

  group('whoever looks after somebody', () {
    const raj = '/you/family/people/cared-raj';

    testWidgets('sees which dose is not marked, and is told to ask and not to act', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: raj));
      expect(find.text('1 dose not marked'), findsOneWidget);
      expect(find.text('Ask first. It may be taken.'), findsOneWidget);
      expect(find.text('As of 12:50 PM'), findsOneWidget);
      final rows = tester.widgetList<EmdRow>(find.byType(EmdRow)).where((r) => r.sub == 'Not marked');
      expect(rows.single.title, 'Vitamin B12 500 mcg');
      await phone.press('Call Raj');
      expect(find.textContaining('+910000000014'), findsOneWidget);
    });

    testWidgets('an SOS comes first on Home and on their page, with 112', (tester) async {
      final phone = await openPhone(tester, const PatientApp(), change: (s) => s.relativeSos = true);
      expect(tester.widget<EmdRow>(find.byType(EmdRow).first).title, 'Raj sent an SOS');
      await phone.press(RegExp('^Raj'));
      expect(phone.page, 'caredPerson');
      expect(find.text('Raj sent an SOS'), findsOneWidget);
      expect(find.textContaining('112'), findsOneWidget);
    });

    testWidgets('finds them under Family, and Home stays their own', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/care/RAJ24K'), change: (s) => s.empty = true);
      await phone.press('Look after Raj');
      expect(phone.page, 'family');
      await phone.press(RegExp('^Raj Patel, Not confirmed yet'));
      expect(phone.page, 'caredPerson');
      await phone.wait(const Duration(seconds: 4)); // the toast says the same
      expect(find.text('Raj has to confirm that it is you'), findsOneWidget);
      expect(find.byType(EmdDial), findsNothing, reason: 'nothing of their day before the yes');
      expect(find.text('Call Raj'), findsNothing);
      await later(phone);
      expect(find.text('Raj’s day'), findsOneWidget);
      await phone.wait(const Duration(seconds: 3));
      await phone.press('Back');
      await phone.press('Back');
      expect(phone.page, 'home');
      expect(find.text('Raj'), findsNothing);
      expect(find.text('Add a medicine'), findsOneWidget, reason: 'the first day of the person who is signed in');
    });

    testWidgets('sees on You that somebody needs a look, as a number without a name', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/you'));
      expect(find.text('1 to check'), findsOneWidget);
      expect(find.textContaining('Raj'), findsNothing);
      await phone.press(RegExp('^Family'));
      expect(phone.page, 'family');
    });

    testWidgets('can leave, and then sees nothing of them any more', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/you/family'));
      await phone.press(RegExp('^Raj Patel, 1 dose'));
      await show(tester, phone, 'Stop looking after Raj');
      await phone.press('Stop looking after Raj');
      await phone.press('Stop');
      expect(phone.page, 'family');
      expect(find.bySemanticsLabel(RegExp('^Raj Patel')), findsNothing);
    });

    testWidgets('an invitation that is over, or for another number, shows nobody', (tester) async {
      await openPhone(tester, const PatientApp(first: '/care/OLD000'));
      expect(find.text('This invitation is over'), findsOneWidget);
      expect(find.byType(EmdWay), findsNothing);
    });

    testWidgets('says no and nothing is kept', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/care/MEE7RA'));
      expect(find.text('They see your name, your email and when you look.'), findsOneWidget);
      await phone.press('No, thank you');
      expect(phone.memory.read(caredPeopleProvider).value?.map((p) => p.name), isNot(contains('Meera Patel')));
    });
  });

  group('being looked after', () {
    const aanya = '/you/family/carers/carer-aanya';

    testWidgets('nothing is chosen beforehand, and the consent says all of it', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/you/family/invite'));
      expect(tester.widget<EmdButton>(find.byType(EmdButton).last).onPressed, isNull);
      await phone.press(RegExp('^Raj'));
      await phone.press(RegExp('^Missed dose'));
      await phone.press(RegExp('^SOS'));
      await phone.press('30 days');
      expect(
        find.text(
          'Raj will see missed dose, SOS, until 12 Jul 2026. Nothing is shown before you confirm who accepted.',
        ),
        findsOneWidget,
      );
      await phone.press('Ask Raj');
      expect(phone.page, 'carer');
      expect(find.text('Send Raj the link'), findsOneWidget);
      final carer = phone.memory.read(carersProvider).value!.first;
      expect(carer.state, CarerState.invited);
      expect(carer.items, [CareItem.missedDose, CareItem.sos]);
      await phone.press('Back');
      expect(phone.page, 'home', reason: 'a second Ask would be a second invitation');
    });

    testWidgets('says who accepted before that one sees anything', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/you/family/invite'));
      Carer raj() => phone.memory.read(carersProvider).value!.first;
      await phone.press(RegExp('^Raj'));
      await phone.press(RegExp('^SOS'));
      await phone.press('Ask Raj');
      expect(find.text('Send Raj the link'), findsOneWidget);
      await later(phone);
      expect(raj().state, CarerState.accepted);
      expect(find.text('Is it Raj who accepted?'), findsOneWidget);
      expect(find.text('raj.patel@example.com'), findsOneWidget);
      await phone.press('Call Raj');
      expect(find.textContaining(raj().phone), findsOneWidget);
      await phone.press('Yes, it is Raj');
      expect(raj().state, CarerState.active);
      expect(find.text('Has not looked yet'), findsOneWidget);
    });

    testWidgets('a stranger who accepted is stopped with one press', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/you/family/invite'));
      await phone.press(RegExp('^Raj'));
      await phone.press(RegExp('^SOS'));
      await phone.press('Ask Raj');
      await later(phone);
      await phone.press('No, stop it');
      expect(phone.memory.read(carersProvider).value!.map((c) => c.name), ['Aanya Patel']);
    });

    testWidgets('somebody new needs a name and a number that can be right', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/you/family/invite'));
      await phone.press(RegExp('^Someone else'));
      await show(tester, phone, 'Next visit');
      await phone.press(RegExp('^Next visit'));
      await phone.press('Ask them');
      expect(phone.page, 'inviteCarer');
      expect(find.byType(EmdField), findsNWidgets(2));
      await tester.enterText(find.byType(EditableText).at(0), 'Kiran Patel');
      await tester.enterText(find.byType(EditableText).at(1), '00000 00055');
      await phone.wait();
      await phone.press('Ask Kiran');
      expect(phone.memory.read(carersProvider).value!.first.phone, '+910000000055');
    });

    testWidgets('what a carer sees changes at once, and the last thing can only be stopped', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: aanya));
      Set<CareItem> seen() => phone.memory.read(carersProvider).value!.single.items.toSet();
      await phone.press(RegExp('^Next visit'));
      expect(seen(), {CareItem.doses, CareItem.sos});
      await phone.press(RegExp('^Today’s medicines'));
      await phone.press('SOS');
      expect(seen(), {CareItem.sos}, reason: 'to show nothing is to stop');
      await phone.press('Stop');
      await phone.press('Stop');
      expect(phone.memory.read(carersProvider).value, isEmpty);
    });

    testWidgets('the person can open the page the carer sees', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: aanya));
      await show(tester, phone, 'See what Aanya sees');
      await phone.press(RegExp('^See what Aanya sees'));
      expect(find.text('2 of 7 taken'), findsOneWidget);
      expect(find.text('Readings'), findsOneWidget, reason: 'only the key on the page below: readings are not shared');
    });

    testWidgets('Privacy lists a relative beside doctors, and opens the page to stop it', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/privacy'));
      await phone.press(RegExp('^Aanya Patel'));
      expect(phone.page, 'carer');
    });
  });
}
