import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/shared/queue.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const _visit = '/my-visit/v-sunita', _checkIn = '$_visit/check-in', _sharing = '$_visit/sharing';

void main() {
  setUpAll(loadLetters);

  PretendPhone tools(Phone phone) => phone.memory.read(phoneToolsProvider) as PretendPhone;
  MyVisitSharing sharing(Phone phone) => phone.memory.read(myVisitSharingProvider('v-sunita')).requireValue;
  EmdSwitch switchAt(WidgetTester tester, int i) => tester.widgetList<EmdSwitch>(find.byType(EmdSwitch)).elementAt(i);
  Future<void> flip(WidgetTester tester, Phone phone, int i) async {
    await tester.tap(find.byType(EmdSwitch).at(i));
    await phone.wait();
  }

  testWidgets('a check-in chooses nothing beforehand, and every step has the way to 112', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _checkIn));
    Future<void> callForHelp() => phone.press('Call 112');
    bool canGoOn() => tester.widget<EmdButton>(find.byType(EmdButton).last).onPressed != null;

    await callForHelp();
    expect(canGoOn(), isFalse);
    await phone.press('Worse');
    await phone.press('Next');
    await callForHelp();
    expect(canGoOn(), isFalse, reason: 'silence is not "None of these"');
    await phone.press('Dizzy');
    await phone.press('None of these');
    await phone.press('Next');
    await callForHelp();
    expect(find.text('Dizzy'), findsNothing, reason: '"None of these" takes the others back');
    await phone.press('Send to Dr. Nair');
    await callForHelp();
    expect(tools(phone).done.where((n) => n.endsWith('112')), hasLength(4));
  });

  testWidgets('a check-in that did not arrive is not called sent, and keeps every answer', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _checkIn));
    await phone.press('Worse');
    await phone.press('Next');
    await phone.press('Dizzy');
    await phone.press('Next');
    await tester.enterText(find.byType(EditableText), 'Chakkar aaya subah');
    phone.server.switches.offline = true;
    await phone.press('Send to Dr. Nair');
    expect(find.text('Sent to Dr. Nair'), findsNothing);
    expect(find.text('Chakkar aaya subah'), findsOneWidget);

    phone.server.switches.offline = false;
    await phone.press('Send to Dr. Nair');
    expect(find.text('Sent to Dr. Nair'), findsOneWidget);
    final answer = phone.memory.read(myVisitProvider('v-sunita')).requireValue.checkIn.answer!;
    expect(answer.feeling, CheckInFeeling.worse);
    expect(answer.symptoms, [CheckInSymptom.dizzy]);
    expect(answer.note, 'Chakkar aaya subah');
  });

  testWidgets('withdrawing asks first, and then the clinic sees nothing any more', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _sharing));
    await phone.press(RegExp('^Nair Family Clinic'));
    await phone.press('Withdraw');
    await phone.press('Keep sharing');
    expect(sharing(phone).shares, hasLength(2));
    phone.server.switches.offline = true;
    await phone.press('Withdraw');
    await phone.press('Withdraw access');
    expect(find.textContaining('can no longer see'), findsNothing);
    phone.server.switches.offline = false;
    await phone.press('Withdraw');
    await phone.press('Withdraw access');
    expect(find.text('Nair Family Clinic can no longer see your record'), findsOneWidget);
    expect(sharing(phone).shares.single.recipient, 'City Diagnostics Lab');
  });

  testWidgets('what is shared can be less, but nothing at all means withdrawing', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _sharing));
    await phone.press(RegExp('^Nair Family Clinic'));
    await phone.press('Change');
    for (final kind in ['Visits', 'Prescriptions', 'Lab reports', 'Home readings']) {
      await phone.press(RegExp('^$kind'));
    }
    expect(find.text('To share nothing, go back and withdraw.'), findsOneWidget);
    expect(tester.widget<EmdButton>(find.widgetWithText(EmdButton, 'Save')).onPressed, isNull);
    await phone.press(RegExp('^Prescriptions'));
    await phone.press('Save');
    expect(sharing(phone).shares.first.kinds, [RecordKind.prescription]);
  });

  testWidgets('nobody is in research without a yes, and a switch moves only when the server knows', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _sharing));
    expect(switchAt(tester, 1).on, isFalse);
    phone.server.switches.offline = true;
    await flip(tester, phone, 1);
    await flip(tester, phone, 0);
    expect((switchAt(tester, 0).on, switchAt(tester, 1).on), (true, false));
    phone.server.switches.offline = false;
    await flip(tester, phone, 0);
    expect(sharing(phone).followUp.agreed, isFalse);
  });

  testWidgets('no dose has a reminder before the patient and the phone allow it', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _visit));
    Iterable<Reminder> on() => phone.memory.read(remindersProvider).where((r) => r.id.startsWith('v-sunita/') && r.on);
    await phone.press(RegExp('^Reminders'));
    expect(on(), isEmpty);
    tools(phone).refuses = {PhonePermission.notifications};
    await flip(tester, phone, 0);
    expect(on(), isEmpty);
    expect(find.textContaining('nothing is on'), findsOneWidget);
    tools(phone).refuses = {};
    await flip(tester, phone, 0);
    expect(on().single.label, 'Glimepiride 1 mg');
    await phone.press('Done');
    expect(find.text('1 of 4'), findsOneWidget);
  });

  testWidgets('a sugar value is checked before it is kept, and the page says where it stays', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _visit));
    int kept() => phone.memory.read(readingsProvider).where((r) => r.measure == 'glucose').length;
    final before = kept();
    await tester.drag(find.byType(EmdSlab).first, const Offset(0, -600));
    await phone.wait();
    await phone.press(RegExp('^Log sugar'));
    expect(find.text('Kept on this phone only'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '11200');
    await phone.press('Save');
    expect(find.textContaining('Enter a number from'), findsOneWidget);
    expect(kept(), before);
    await tester.enterText(find.byType(EditableText), '112');
    await phone.press('Save');
    expect(kept(), before + 1);
  });

  testWidgets('a message of the doctor stays in the field until it was sent, and is sent once', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/chat?id=r-arjun'));
    List<ClinicMessage> written() => [
      for (final r in phone.memory.read(followUpsProvider).requireValue.replies)
        for (final m in r.messages)
          if (m.sender == ClinicMessageSender.doctor) m,
    ];
    await tester.enterText(find.byType(EditableText), 'Please come today');
    await phone.wait();
    phone.server.switches.offline = true;
    await phone.press('Send');
    expect(find.descendant(of: find.byType(EmdBubble), matching: find.text('Please come today')), findsNothing);
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, 'Please come today');
    phone.server.switches.offline = false;
    await phone.press('Send');
    expect(written().single.text, 'Please come today');
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, isEmpty);
  });

  testWidgets('a sample chat says so, needs no server, and answers typed words with 112', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/chat'));
    expect(find.text('Nothing here is sent'), findsOneWidget);
    phone.server.switches.offline = true;
    await tester.enterText(find.byType(EditableText), 'Saans phool rahi hai');
    await phone.wait();
    await phone.press('Send');
    await phone.wait();
    expect(find.textContaining('112 par call karein'), findsOneWidget);
  });

  testWidgets('a patient who came through a link does not get into the clinic app', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: _sharing));
    await phone.press('Back');
    expect(phone.page, 'pxVisit');
    expect(find.bySemanticsLabel('Back'), findsNothing);
  });

  testWidgets('a visit is booked with a name and a number, and can be cancelled', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/book'));
    Future<List<QueuedVisit>> online() async => [
      for (final v in (await phone.answer(phone.memory.read(clinicDayProvider.future))).queue)
        if (v.bookedBy == VisitSource.website && v.name == 'Asha Rao') v,
    ];
    expect(tester.widget<EmdButton>(find.byType(EmdButton)).onPressed, isNull, reason: 'no time is chosen beforehand');
    await phone.press(RegExp('^Friday'));
    await phone.press('Next');
    await tester.enterText(find.byType(EditableText).last, '12345');
    await phone.press('Book, ₹400');
    expect(find.text('Write a name'), findsOneWidget);
    expect(find.text('Write 10 digits'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'Asha Rao');
    await tester.enterText(find.byType(EditableText).last, '98765 43210');
    phone.server.switches.offline = true;
    await phone.press('Book, ₹400');
    expect(find.text('Booked'), findsNothing);
    phone.server.switches.offline = false;
    await phone.press('Book, ₹400');
    expect(find.text('Booked'), findsOneWidget);
    expect(await online(), hasLength(1));

    await phone.press('Cancel the visit');
    await phone.press('Cancel the visit');
    expect(find.text('Free times'), findsOneWidget);
    expect(await online(), isEmpty);
  });

  testWidgets('a scanned code opens the visit once, and only with the year of birth', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/v/7K2M9Q'));
    Future<void> tryYear(String year) async {
      await tester.enterText(find.byType(EditableText), year);
      await phone.wait();
      await phone.press('Open the visit');
    }

    await tryYear('1990');
    expect(phone.page, 'pxCode');
    await tryYear('1974');
    expect(phone.page, 'pxVisit');
    final again = phone.memory.read(clinicPageRepository).openCode('7K2M9Q', birthYear: 1974);
    final refused = await phone.answer(again.then<Object?>((_) => null, onError: (Object e) => e));
    expect((refused! as Refused).code, 'code_ended');
  });

  testWidgets('three wrong years end the code', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/v/7K2M9Q'));
    await tester.enterText(find.byType(EditableText), '1990');
    await phone.wait();
    for (var i = 0; i < 3; i++) {
      await phone.press('Open the visit');
    }
    expect(find.text('This code has ended'), findsWidgets);
    expect(find.byType(EditableText), findsNothing);
  });

  testWidgets('the code on a token shows the wait of today, in numbers only', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/t/A14'));
    expect(phone.page, 'pxQueue');
    expect(find.text('A14'), findsOneWidget);
    expect(find.text('inside now'), findsOneWidget);
    final names = [for (final t in phone.memory.read(deskProvider).requireValue.tokens) t.name];
    for (final name in names) {
      expect(find.textContaining(name), findsNothing, reason: name);
    }
    await phone.press('Call the clinic');
    expect(tools(phone).done, isNotEmpty);
    await phone.answer(phone.memory.read(deskProvider.notifier).set('A14', state: TokenState.called));
    expect(find.textContaining('Your turn. Room'), findsOneWidget);
  });

  testWidgets('a token of another day shows no wait', (tester) async {
    await openPhone(tester, const ProviderApp(first: '/t/Z99'));
    expect(find.text('This number is not from today'), findsOneWidget);
  });
}
