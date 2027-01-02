import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/shared/visit_words.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

/// Tuesday 16 June: the visit of the samples is at 3 PM, in person, with the number A7.
DateTime _onTheDay(int hour, int minute) => Day(2026, 6, 16).at(hour * 60 + minute);

void main() {
  setUpAll(loadLetters);

  group('a code from the clinic', () {
    testWidgets('brings the prescription into the records, once', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/clinic-code'));
      await tester.enterText(find.byType(EditableText), 'k7q2 48');
      await phone.wait();
      await phone.press('Go on');
      expect(phone.page, 'codeFound');
      expect(find.text('Telmisartan 40 mg'), findsOneWidget);
      expect(find.text('Aarav Patel'), findsOneWidget);
      await phone.press('Put it into my records');
      expect(phone.page, 'recordDetail');
      expect([for (final m in phone.server.list('listMedicines')) m['name']], contains('Telmisartan'));
      await phone.wait(const Duration(seconds: 6)); // the message at the top lies over the key
      await phone.press('Back');
      expect(phone.page, 'ehr');
      await phone.press('Add a record');
      await phone.press('Clinic code');
      await tester.enterText(find.byType(EditableText), 'K7Q248');
      await phone.wait();
      await phone.press('Go on');
      expect(find.text('This code does not work'), findsOneWidget);
      expect(find.text('Put it into my records'), findsNothing);
    });

    testWidgets('of somebody else tells nothing about them', (tester) async {
      await openPhone(tester, const PatientApp(first: '/clinic-code/7K2M9Q'));
      expect(find.text('This code is for somebody else'), findsOneWidget);
      expect(find.text('Prescription'), findsNothing);
      expect(find.textContaining('Dr.'), findsNothing);
    });
  });

  group('the place in the queue', () {
    testWidgets('shows my number, who is inside and about when, and names nobody', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/visits/1'));
      expect(find.text('Directions'), findsOneWidget);
      expect(find.text('My place in the queue'), findsNothing, reason: 'it is four days before');
      phone.clock.at = _onTheDay(14, 40);
      await phone.wait(const Duration(minutes: 2));
      await phone.press('My place in the queue');
      expect(phone.page, 'queue');
      expect(find.text('A7'), findsOneWidget);
      expect(find.text('inside now'), findsOneWidget);
      expect(find.text('3:25 PM'), findsOneWidget);
      expect(find.textContaining('25 minutes late'), findsOneWidget);
      phone.clock.at = _onTheDay(15, 26);
      phone.memory.invalidate(visitQueueProvider('1'));
      await phone.wait();
      expect(find.text('Your turn. Please go in'), findsOneWidget);
    });

    testWidgets('is there before the clinic opens, with the time it opens', (tester) async {
      await openPhone(tester, const PatientApp(first: '/visits/1/queue'));
      expect(find.textContaining('Opens Tue 16 Jun, 9:00 AM'), findsOneWidget);
      expect(find.text('before you'), findsNothing);
      expect(find.text('I cannot come'), findsOneWidget);
    });
  });

  group('the visit is one place', () {
    testWidgets('the next visit stands on top of Doctors, and its page has what is needed at the clinic', (
      tester,
    ) async {
      final phone = await openPhone(tester, const PatientApp(first: '/doctors'));
      expect(
        tester.getTopLeft(find.text('Dr. Amita Rao')).dy,
        lessThan(tester.getTopLeft(find.text('Find a doctor')).dy),
      );
      expect(find.text('Check in'), findsNothing, reason: 'it is four days before');
      await phone.press('All your visits');
      expect(phone.page, 'appointments');
      expect(find.text('Clinic code'), findsOneWidget);
      await phone.press(RegExp('^Check in'));
      expect(phone.page, 'abhaScan');
    });

    testWidgets('without a booking Doctors leads there too', (tester) async {
      final phone = await openPhone(tester, const PatientApp(first: '/doctors'), change: (s) => s.empty = true);
      await phone.press('Check in or clinic code');
      expect(phone.page, 'appointments');
      expect(find.text('Clinic code'), findsOneWidget);
    });

    Finder onRow(String word) => find.descendant(of: find.byType(VisitRow), matching: find.text(word));

    testWidgets('on its day Home offers the check-in, the number stays the same, and then the queue', (tester) async {
      final phone = await openPhone(tester, const PatientApp());
      phone.clock.at = _onTheDay(14, 40);
      await phone.wait(const Duration(minutes: 2));
      await tester.ensureVisible(onRow('Check in'));
      await phone.press('Check in');
      await phone.wait(const Duration(seconds: 3));
      await phone.press('Share and get a token');
      expect(phone.page, 'queue');
      expect(find.text('You are checked in'), findsOneWidget);
      expect(find.text('A7'), findsOneWidget);
      expect(onRow('Check in'), findsNothing, reason: 'it is done');
      await phone.wait(const Duration(seconds: 6)); // the message at the top lies over the key
      await phone.press('Back');
      expect(phone.page, 'home');
      expect(onRow('Check in'), findsNothing);
      await phone.press('Queue');
      expect(phone.page, 'queue');
    });

    testWidgets('without an ABHA the row leads to the queue', (tester) async {
      final phone = await openPhone(tester, const PatientApp(), change: (s) => s.noAbha = true);
      phone.clock.at = _onTheDay(14, 40);
      await phone.wait(const Duration(minutes: 2));
      expect(onRow('Check in'), findsNothing);
      expect(onRow('Queue'), findsOneWidget);
    });
  });

  testWidgets('the doctor reads why the person comes, and nobody has to say it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/rao/book'));
    await phone.press(RegExp('^What is it about'));
    await phone.press('Show a report');
    await tester.enterText(find.byType(EditableText), 'Lipids from May');
    await phone.press('Done');
    expect(find.text('Show a report, Lipids from May'), findsOneWidget);
    await phone.press(RegExp('^Continue'));
    expect(phone.page, 'payment');
    await phone.press(RegExp('Change how you pay|^UPI'));
    await phone.press(RegExp('^At the clinic'));
    await phone.press(RegExp('^Book'));
    expect(phone.page, 'bookingDone');
    final visit = phone.server.list('listVisits').firstWhere((v) => v['reason'] == 'Lipids from May');
    expect((visit['topic'], visit['status']), ('report', 'booked'));
    await phone.press('See the visit');
    expect(find.text('Lipids from May'), findsOneWidget);
  });

  testWidgets('a visit from a distance is offered nowhere before doctors can take one', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/rao'));
    expect(find.text('In clinic'), findsOneWidget);
    for (final far in ['Video', 'Voice', 'Chat']) {
      expect(find.text(far), findsNothing, reason: far);
    }
    expect(phone.page, 'docProfile');
  });

  testWidgets('doctors of the own city come first, and the others are one tap away', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/results'));
    expect(phone.page, 'docResults');
    expect(find.text('Dr. Amita Rao'), findsOneWidget);
    await phone.press(RegExp('^Pune'));
    expect(find.text('Dr. Arjun Kulkarni'), findsOneWidget);
    expect(find.text('Dr. Amita Rao'), findsNothing);
  });

  testWidgets('the notes of a visit say what to do in plain words', (tester) async {
    await openPhone(tester, const PatientApp(first: '/records/papers/cardiology-follow-up'));
    expect(find.text('What to do'), findsOneWidget);
    expect(find.text('Lipid profile'), findsOneWidget);
  });
}
