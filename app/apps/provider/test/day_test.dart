import 'package:emd_data/emd_data.dart';
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(loadLetters);

  Future<FollowUps> replies(Phone phone) => phone.answer(phone.memory.read(followUpsProvider.future));
  double top(WidgetTester tester, String name) => tester.getTopLeft(find.textContaining(name).first).dy;

  testWidgets('a possible red flag stays on top until it is called and marked as done', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    expect(top(tester, 'Arjun Mehta'), lessThan(top(tester, 'Bukhar')));
    expect(find.text('Possible red flag, day 3'), findsOneWidget);
    expect(find.text('Mark as done'), findsNothing);

    await phone.press('Call Arjun');
    expect((await replies(phone)).replies.first.calledAt, isNotNull);
    expect(find.text('Arjun Mehta, 34'), findsOneWidget, reason: 'a call does not close it');

    await tester.pump(const Duration(seconds: 1));
    await phone.press('Mark as done');
    expect(find.text('Arjun Mehta, 34'), findsNothing);
    expect(find.text('Sunita Deshmukh, 52'), findsOneWidget);
  });

  testWidgets('a double tap on the call does not close the reply', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    await phone.press('Call Arjun');
    await phone.press('Mark as done');
    expect((await replies(phone)).replies.first.doneAt, isNull);
  });

  testWidgets('an offered visit does not close a red flag, and is offered once', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    await phone.press('Offer a visit today');
    expect(find.textContaining('no answer yet'), findsOneWidget);
    expect(find.bySemanticsLabel('Offer a visit today'), findsNothing);
    expect(find.text('Mark as done'), findsNothing);
  });

  testWidgets('without a connection nothing is done, and the page says so', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    await phone.press(RegExp('^Routine'));
    await phone.press(RegExp('^Refill requests'));
    await phone.press(RegExp('Telmisartan 40 mg'));
    await phone.press('Yes, give it'); // it is not in the file of Rohit
    phone.server.switches.offline = true;
    await phone.press('Approve refill');
    expect(find.text('You are offline'), findsWidgets);
    expect(find.text('Refill approved'), findsNothing);
    phone.server.switches.offline = false;
    await phone.press('Approve refill');
    expect(find.text('Refill approved'), findsOneWidget);
    expect((await replies(phone)).refillRequests.where((r) => r.approvedAt != null).single.medicine, 'Telmisartan');
  });

  testWidgets('a second tap on "Mark as done" does not call the next patient', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    await phone.press('Call Arjun');
    await tester.pump(const Duration(seconds: 1));
    await phone.press('Mark as done');
    await phone.press('Call Sunita');
    expect((await replies(phone)).replies.where((r) => r.id == 'r-sunita').single.calledAt, isNull);
  });

  testWidgets('when somebody cannot come, a second visit can be offered', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    await phone.press('Offer a visit today');
    final arjun = phone.server.live<Map<String, Object?>>('getFollowUps')['replies']! as List;
    final offer = (arjun.first as Map)['offeredVisit'] as Map..['answer'] = 'other_time';
    phone.memory.invalidate(followUpsProvider);
    await phone.wait();
    expect(find.textContaining('Arjun cannot come'), findsOneWidget);
    await phone.press('Offer a visit today');
    final now = (await replies(phone)).replies.first.offeredVisit!;
    expect(now.answer, VisitOfferAnswer.waiting);
    expect(now.startsAt.isAfter(DateTime.parse(offer['startsAt'] as String)), isTrue);
  });

  testWidgets('without a number an offered visit alone does not close a red flag, a message does', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    final all = phone.server.live<Map<String, Object?>>('getFollowUps')['replies']! as List;
    (all.first as Map).remove('phone');
    phone.memory.invalidate(followUpsProvider);
    await phone.wait();
    await phone.press('Offer a visit today');
    expect(find.text('Mark as done'), findsNothing);
    phone.clock.skip(const Duration(minutes: 1));
    await phone.answer(phone.memory.read(clinicRepository).writeTo('r-arjun', 'Kripya aaj aaiye', key: newKey()));
    await phone.wait();
    expect(find.text('Mark as done'), findsOneWidget);
  });

  testWidgets('a walk-in says name, phone, age and sex, and then has a time', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.doctor));
    Future<List<QueuedVisit>> queue() async => (await phone.answer(phone.memory.read(clinicDayProvider.future))).queue;
    final field = find.byType(EditableText);
    await phone.press('Add a walk-in');
    await tester.enterText(field.first, 'Asha Rao');
    await phone.press('Add to the queue');
    for (final missing in ['10 digits are needed', 'Write the age in years', 'Choose one']) {
      expect(find.text(missing), findsOneWidget);
    }
    expect(await queue(), hasLength(5));

    await tester.enterText(field.at(1), '90000 77041');
    await tester.enterText(field.at(2), '34');
    await phone.press('Female');
    await phone.press('Add to the queue');
    expect(find.text('Asha Rao is in the queue for 2:15 PM'), findsOneWidget);
    final added = (await queue()).last;
    expect((added.name, added.phone, added.age, added.sex), ('Asha Rao', '+919000077041', 34, PatientSex.female));

    await tester.drag(find.text('Start the visit'), const Offset(0, -900));
    await phone.wait();
    await phone.press(RegExp('^Asha Rao'));
    expect(find.text('+91 90000 77041'), findsOneWidget);
    expect(find.text('Age not recorded'), findsNothing);
  });

  testWidgets('a child who walks in comes with a grown-up', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.doctor));
    await phone.press('Add a walk-in');
    await tester.enterText(find.bySemanticsLabel('Name'), 'Vihaan More');
    await tester.enterText(find.bySemanticsLabel('Phone number'), '90000 77041');
    await tester.enterText(find.bySemanticsLabel('Age'), '4');
    await phone.press('Male');
    await phone.press('Add to the queue');
    expect(find.text('A child needs a grown-up'), findsOneWidget);
  });

  testWidgets('who is not here yet cannot be taken next, and an open fee shows', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.doctor));
    expect(find.textContaining('fee due', findRichText: true), findsOneWidget);
    await tester.drag(find.text('Start the visit'), const Offset(0, -500));
    await phone.wait();
    await phone.press(RegExp('^Rohit Joshi'));
    expect(find.text('Not here yet'), findsOneWidget);
    expect(find.text('Take next'), findsNothing);
  });

  testWidgets('the face of who is next opens the page they share', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(role: StaffRole.doctor));
    expect(phone.memory.read(clinicVisitProvider('v-sunita')).requireValue.patientId, 'pt-sunita');
    await phone.press(RegExp(r'Open the readings of Sunita Deshmukh$'));
    expect(phone.page, 'dxPatientTrack');
    await phone.press('Start the visit');
    expect(phone.page, 'dxConsult');
  });

  testWidgets('a possible red flag rings until somebody has seen it, and stays open', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    await phone.press('Seen, stop ringing');
    expect((await replies(phone)).replies.first.seenAt, isNotNull);
    expect(find.text('Seen, stop ringing'), findsNothing);
    expect(find.text('Mark as done'), findsNothing);
  });

  testWidgets('who has no app is on the call list until called', (tester) async {
    final phone = await openPhone(tester, const ProviderApp(first: '/follow-ups'));
    await phone.press(RegExp('^Routine'));
    await phone.press(RegExp('^To call'));
    await phone.press('Call Meena Kulkarni');
    final people = (await replies(phone)).toCall;
    expect(people.where((p) => p.calledAt != null).single.name, 'Meena Kulkarni');
    expect(find.textContaining('You opened the call'), findsOneWidget);
  });
}
