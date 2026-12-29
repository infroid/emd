import 'dart:typed_data';

import 'package:emd_data/emd_data.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/doctors/chat_controller.dart';
import 'package:emd_patient/features/visits/booking_screen.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _chat = '/doctors/rao/chat';

/// What the pretend server has of the chat, newest first.
Future<List<DoctorMessage>> _onServer(Phone phone) async {
  final page = phone.memory.refresh(doctorMessagesProvider('rao').future);
  await phone.wait();
  return (await page).items;
}

void main() {
  testWidgets('a doctor who is not in the register can be read about, not booked or written to', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/kavya-reddy'));
    expect(find.text('Not verified yet'), findsOneWidget);
    await phone.press('Not open for booking');
    expect(phone.page, 'docProfile');
    expect(find.bySemanticsLabel(RegExp('^Message ')), findsNothing);
    await tester.tap(find.bySemanticsLabel(RegExp('^In clinic, .*₹')), warnIfMissed: false);
    await phone.wait();
    expect(phone.page, 'docProfile');
  });

  testWidgets('a tap on a way to see the doctor books that doctor that way', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/rao'));
    await phone.press(RegExp('^In clinic'));
    expect(phone.page, 'booking');
    final booking = tester.widget<BookingScreen>(find.byType(BookingScreen));
    expect((booking.id, booking.kind), ('rao', VisitKind.inPerson.name));
  });

  testWidgets('a doctor is only shown as saved when the server has it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/rao'));
    phone.server.switches.offline = true;
    await phone.press('Save this doctor');
    expect(find.bySemanticsLabel('Save this doctor'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);
    phone.server.switches.offline = false;
    await phone.wait(const Duration(seconds: 6));
    await phone.press('Save this doctor');
    expect(find.bySemanticsLabel('Saved. Tap to remove'), findsOneWidget);
  });

  testWidgets('filters count while they are chosen and change the list only with the button', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/results'));
    expect(find.textContaining('found'), findsNothing, reason: 'nothing was asked for yet');
    await phone.press('Filters');
    await tester.tap(find.byType(EmdSwitch).first);
    await phone.wait();
    expect(find.text('Show 49'), findsOneWidget);
    expect(find.textContaining('found'), findsNothing, reason: 'the list is the same until the button');
    await tester.ensureVisible(find.text('More filters'));
    await phone.press('More filters');
    expect(find.text('Qualification'), findsOneWidget);
    await phone.press('Show 49');
    expect(find.text('49 found, 1 filter'), findsOneWidget);
  });

  testWidgets('the main doctor changes with the button, and not when the phone is offline', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/family-doctor'));
    Future<String?> main() async {
      final person = phone.memory.refresh(personProvider.future);
      await phone.wait();
      return (await person).mainDoctor?.name;
    }

    await phone.press(RegExp('Dr. Arjun Kumar'));
    expect(await main(), 'Dr. Amita Rao');
    phone.server.switches.offline = true;
    await phone.press('Choose Dr. Arjun Kumar');
    expect(phone.page, 'pcpPicker');
    phone.server.switches.offline = false;
    expect(await main(), 'Dr. Amita Rao');
    await phone.press('Choose Dr. Arjun Kumar');
    expect(await main(), 'Dr. Arjun Kumar');
  });

  testWidgets('a message that did not get through stays, says so, and arrives once', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _chat));
    final before = (await _onServer(phone)).length;
    phone.server.switches.offline = true;
    await tester.enterText(find.byType(EditableText), 'Can I walk today?');
    await phone.wait();
    await phone.press('Send');
    expect(find.text('Not sent'), findsOneWidget);
    await phone.press('Try again');
    expect(find.text('Still offline. Your message is kept here'), findsOneWidget);
    phone.server.switches.offline = false;
    await phone.press('Try again');
    expect(find.text('Not sent'), findsNothing);
    expect(find.text('Can I walk today?'), findsOneWidget);
    final now = await _onServer(phone);
    expect(now.length, before + 1);
    expect(now.first.text, 'Can I walk today?');
  });

  testWidgets('what was written waits in the chat, and is gone for the next person', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/rao'));
    await phone.press(RegExp('^Message '));
    await tester.enterText(find.byType(EditableText), 'One more question');
    await phone.press('Back');
    await phone.press(RegExp('^Message '));
    expect(find.text('One more question'), findsOneWidget);
    expect((await _onServer(phone)).first.text, isNot('One more question'));
    await phone.press('Back');
    phone.memory.read(sessionProvider.notifier)
      ..close()
      ..open('someone else');
    await phone.wait();
    await phone.press(RegExp('^Message '));
    expect(find.text('One more question'), findsNothing);
  });

  testWidgets('a record goes out only after its end was shown, and with that end', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _chat));
    final before = (await _onServer(phone)).length;
    Future<void> pick() async {
      await phone.press('Add a photo, record or PDF');
      await phone.press('Record, View only');
      await phone.press(RegExp('Lipid'));
    }

    await pick();
    await phone.press('24 hours');
    expect(find.textContaining('Open until Sat 13 Jun, 1:05'), findsOneWidget);
    await phone.press('Cancel');
    expect((await _onServer(phone)).length, before);

    await pick();
    await phone.press('24 hours');
    await phone.press('Send to Dr. Rao');
    final sent = (await _onServer(phone)).first;
    expect(sent.record!.until.difference(phone.clock.now()), const Duration(hours: 24));
    expect(find.textContaining('View only until Sat 13 Jun, 1:05'), findsOneWidget);
  });

  testWidgets('a file is named as sent only when the server has it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _chat));
    phone.server.switches.failingCalls.add('sendDoctorMessage');
    await phone.press('Add a photo, record or PDF');
    await phone.press(RegExp('^PDF'));
    expect(find.textContaining('lab report.pdf'), findsOneWidget);
    expect(find.text('Not sent'), findsOneWidget);
    phone.server.switches.failingCalls.clear();
    await phone.press('Try again');
    expect((await _onServer(phone)).first.file!.name, 'lab report.pdf');
    expect(find.textContaining('lab report.pdf'), findsOneWidget);
  });

  test('a file that the server would refuse is refused before it leaves the phone', () {
    String? refused(String mime, int bytes, {int? pages}) =>
        refusalOf(PickedFile(name: 'a file', mime: mime, bytes: Uint8List(bytes), pages: pages));
    expect(refused('image/png', photoLimit), isNull);
    expect(refused('image/png', photoLimit + 1), 'file_too_big');
    expect(refused('application/pdf', 1000, pages: pageLimit), isNull);
    expect(refused('application/pdf', 1000, pages: pageLimit + 1), 'too_many_pages');
    expect(refused('application/msword', 1000), 'file_type_not_accepted');
  });
}
