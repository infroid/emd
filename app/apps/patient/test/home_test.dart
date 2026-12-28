import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  testWidgets('a dose is only logged after the sheet, and the dial counts it', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    final before = phone.memory.read(takenDosesProvider).length;
    await phone.press(RegExp('Take Omeprazole'));
    expect(find.text('Omeprazole, for Aarav'), findsOneWidget);
    expect(phone.memory.read(takenDosesProvider).length, before);
    await phone.press('I took it');
    expect(phone.memory.read(takenDosesProvider).length, before + 1);
    expect(find.text('3 of 7 taken'), findsOneWidget);
    expect(find.text('Up to date'), findsNothing, reason: 'the disc says "Taken" first');
    await phone.wait(const Duration(seconds: 2));
    expect(find.text('Up to date'), findsOneWidget);
  });

  testWidgets('cancel logs nothing', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    final before = phone.memory.read(takenDosesProvider);
    await phone.press(RegExp('Take Omeprazole'));
    await phone.press('Cancel');
    expect(phone.memory.read(takenDosesProvider), before);
    expect(find.text('2 of 7 taken'), findsOneWidget);
  });

  testWidgets('a message counts as read once it was opened', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    await phone.press('Notifications, 1 new');
    expect(phone.page, 'notifications');
    await phone.press(RegExp('New, Lipid panel is in'));
    expect(phone.page, 'recordDetail');
    expect(phone.memory.read(notificationsProvider).value!.unread, 0);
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

  testWidgets('without a connection Home says so and comes back', (tester) async {
    final phone = await openPhone(tester, const PatientApp(), change: (s) => s.offline = true);
    expect(find.text('You are offline'), findsOneWidget);
    phone.server.switches.offline = false;
    await phone.press('Try again');
    expect(find.text('2 of 7 taken'), findsOneWidget);
  });
}
