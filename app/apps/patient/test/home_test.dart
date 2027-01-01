import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/home/home_controller.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  testWidgets('a dose is only logged after the sheet, and the ring counts it', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    final before = phone.memory.read(takenDosesProvider).length;
    await phone.press(RegExp('Take Omeprazole'));
    expect(find.textContaining('for Aarav'), findsNothing, reason: 'the app has one person');
    expect(phone.memory.read(takenDosesProvider).length, before);
    await phone.press('I took it');
    expect(phone.memory.read(takenDosesProvider).length, before + 1);
    expect(find.text('3 of 6 doses taken'), findsOneWidget);
    expect(find.text('Up to date'), findsNothing, reason: 'it says "Taken" first');
    await phone.wait(const Duration(seconds: 2));
    expect(find.text('Up to date'), findsOneWidget);
  });

  testWidgets('cancel logs nothing', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    final before = phone.memory.read(takenDosesProvider);
    await phone.press(RegExp('Take Omeprazole'));
    await phone.press('Cancel');
    expect(phone.memory.read(takenDosesProvider), before);
    expect(find.text('2 of 6 doses taken'), findsOneWidget);
  });

  testWidgets('a message counts as read once it was opened, the brief too', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    await phone.press('Notifications, 2 new');
    expect(phone.page, 'notifications');
    await phone.press(RegExp('New, Lipid panel is in'));
    expect(phone.page, 'recordDetail');
    expect(phone.memory.read(notificationsProvider).value!.unread, 0);
    await phone.press('Back');
    await phone.press(RegExp('New, Morning brief'));
    expect(phone.page, 'brief');
    await phone.press('Close');
    expect(find.bySemanticsLabel(RegExp('^New,')), findsNothing);
  });

  testWidgets('all is marked as read at once, or nothing when the server did not hear it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/notifications'));
    phone.server.switches.offline = true;
    await phone.press('Mark all as read');
    expect(find.text('All marked as read'), findsNothing);
    expect(phone.memory.read(phoneSettingsProvider).seenBriefOn, isNull);
    phone.server.switches.offline = false;
    await phone.wait(const Duration(seconds: 6));
    await phone.press('Mark all as read');
    expect(find.text('All marked as read'), findsOneWidget);
    expect(find.bySemanticsLabel('Mark all as read'), findsNothing);
  });

  testWidgets('the brief comes at its time, not when it is switched off, and never for a child', (tester) async {
    final phone = await openPhone(tester, const PatientApp()), memory = phone.memory;
    final reminders = memory.read(remindersProvider.notifier);
    final brief = memory.read(remindersProvider).firstWhere((r) => r.kind == ReminderKind.brief);
    final watching = memory.listen(briefNewsProvider, (_, _) {});
    expect(watching.read(), isNotNull);
    reminders.set(brief.copyWith(at: 14 * 60));
    expect(watching.read(), isNull, reason: 'it is 1:05 PM');
    reminders.set(brief.copyWith(on: false));
    expect(watching.read(), isNull);
    reminders.set(brief);
    expect(watching.read(), isNotNull);
    final child = PersonRequest(name: 'Aarav Patel', phone: '+910000000010', birthDate: Day(2014, 3, 14));
    unawaited(memory.read(personRepository).save(child));
    await phone.wait();
    expect(watching.read(), isNull);
  });

  testWidgets('search finds things on the server and on the phone, and remembers what was opened', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/search'));
    await tester.enterText(find.byType(EditableText), 'heart');
    await phone.wait();
    expect(find.text('Heart rate'), findsOneWidget, reason: 'readings are found on the phone');
    await phone.press('All 5');
    expect(find.text('Dr. Kavya Reddy'), findsOneWidget);
    await phone.press(RegExp('Dr. Amita Rao'));
    expect(phone.page, 'docProfile');
    expect(phone.memory.read(phoneSettingsProvider).searches.first, 'heart');
  });

  testWidgets('the search on Home knows the pages, also by another word', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    await phone.press('Search');
    for (final (said, page) in [
      ('appointment', 'Your visits'),
      ('insur', 'Insurance'),
      ('reminder', 'Reminders'),
      ('SOS', 'Emergency'),
      ('upload', 'Add a record'),
    ]) {
      await tester.enterText(find.byType(EditableText), said);
      await phone.wait();
      expect(find.text(page), findsOneWidget, reason: said);
    }
    await phone.press('Add a record');
    expect(phone.page, 'upload');
  });

  testWidgets('without a connection Home says so and comes back', (tester) async {
    final phone = await openPhone(tester, const PatientApp(), change: (s) => s.offline = true);
    expect(find.text('No internet, updated 12:15 PM'), findsOneWidget);
    expect(find.text('2 of 6 doses taken'), findsOneWidget, reason: 'the medicines are a saved copy');
    phone.server.switches.offline = false;
    await phone.press('Reload');
    expect(find.textContaining('No internet'), findsNothing);
    expect(find.text('2 of 6 doses taken'), findsOneWidget);
  });
}
