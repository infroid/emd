import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';

void main() {
  setUpAll(loadLetters);
  const request = PatientApp(first: '/abha/requests/q1'), consent = PatientApp(first: '/abha/consents/c1');
  List<Map<String, dynamic>> waiting(Phone phone) => phone.server.list('listConsentRequests');
  List<Map<String, dynamic>> running(Phone phone) => phone.server.list('listConsents');
  List<Map<String, dynamic>> over(Phone phone) => phone.server.list('listEndedConsents');

  testWidgets('what is sent is what the page shows: fewer kinds, dates and days', (tester) async {
    final phone = await openPhone(tester, request);
    await phone.press('Prescription');
    await phone.press(RegExp('Change how long'));
    await phone.press(RegExp('^7 days'));
    await phone.press(RegExp('Change the dates'));
    await phone.press(RegExp('^From'));
    tester.semantics.increase(find.semantics.byLabel('Month'));
    await phone.wait();
    await phone.press('Set');
    await phone.press('Done');
    expect(find.text('1\u00a0Feb to 20\u00a0Jun'), findsOneWidget);
    await phone.press(RegExp('^Approve for 7'));
    final given = running(phone).first;
    expect(given['kinds'], ['op_consultation', 'diagnostic_report']);
    expect(given['recordDates'], {'from': '2026-02-01', 'to': '2026-06-20'});
    expect(DateTime.parse(given['endsAt'] as String).difference(phone.clock.now()).inDays, 7);
    await phone.press('Receipt');
    expect(find.textContaining('can see 2 kinds of record'), findsOneWidget);
  });

  testWidgets('with no kind ticked nothing can be approved', (tester) async {
    final phone = await openPhone(tester, request);
    for (final kind in ['Clinic visit', 'Test report', 'Prescription']) {
      await phone.press(kind);
    }
    expect(find.text('To approve, pick at least one'), findsOneWidget);
    await tester.tap(find.textContaining('Approve for'));
    await phone.wait();
    expect((waiting(phone).length, running(phone).length), (2, 3));
  });

  testWidgets('a second tap sends nothing', (tester) async {
    final phone = await openPhone(tester, request, change: (s) => s.delay = const Duration(milliseconds: 200));
    await phone.wait(const Duration(seconds: 2));
    final yes = tester.getCenter(find.textContaining('Approve for'));
    await tester.tapAt(yes);
    await tester.tapAt(yes);
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Sending…'), findsOneWidget);
    await tester.tapAt(yes);
    await phone.wait(const Duration(seconds: 2));
    expect((waiting(phone).length, running(phone).length), (1, 4));
    expect(find.text('Consent given'), findsOneWidget);
  });

  testWidgets('offline nothing is changed, and the page says so', (tester) async {
    final phone = await openPhone(tester, request);
    phone.server.switches.offline = true;
    for (final answer in ['Deny', RegExp('^Approve for')]) {
      await phone.press(answer);
      expect(find.text('You are offline. Nothing was changed'), findsOneWidget);
      await phone.wait(const Duration(seconds: 6));
    }
    expect(phone.page, 'abhaConsentReq');
    expect((waiting(phone).length, running(phone).length), (2, 3));
  });

  testWidgets('a request that was answered elsewhere is gone', (tester) async {
    final phone = await openPhone(tester, request);
    waiting(phone).removeWhere((r) => r['id'] == 'q1');
    await phone.press(RegExp('^Approve for'));
    expect(find.text('That did not work. Nothing was changed'), findsOneWidget);
    expect(find.text('This request is no longer available'), findsOneWidget);
    expect(find.text('Deny'), findsNothing);
    expect(running(phone), hasLength(3));
    await phone.press('See your consents');
    expect(phone.page, 'abhaConsent');
  });

  testWidgets('without a reply the app does not say that nothing happened', (tester) async {
    final phone = await openPhone(tester, request);
    phone.server.switches.lostAnswers.add('approveConsentRequest');
    await phone.press(RegExp('^Approve for'));
    expect(find.text('No answer came. It may have gone through'), findsOneWidget);
    expect(find.text('This request is no longer available'), findsOneWidget);
  });

  testWidgets('deny shares nothing and leaves a receipt', (tester) async {
    final phone = await openPhone(tester, request);
    await phone.press('Deny');
    expect(find.text('Denied. Nothing was shared'), findsOneWidget);
    expect((waiting(phone).length, running(phone).length), (1, 3));
    expect((over(phone).first['id'], over(phone).first['outcome']), ('q1', 'denied'));
    await phone.press('Receipt');
    expect(find.text('Care Management'), findsOneWidget);
  });

  testWidgets('who is in no register is not called verified', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/abha/requests/q2'));
    expect(find.text('Not verified'), findsOneWidget);
    expect(find.text('No official register confirms who this is.'), findsOneWidget);
    await phone.press(RegExp('Change how long'));
    expect(find.text('1 year'), findsNothing);
  });

  testWidgets('sharing stops after a question, and only when the server says so', (tester) async {
    final phone = await openPhone(tester, consent);
    await phone.press('Stop sharing');
    await phone.press('Keep sharing');
    expect(running(phone), hasLength(3));
    phone.server.switches.offline = true;
    await phone.press('Stop sharing');
    await phone.press('Stop');
    expect(find.text('You are offline. Sharing was not stopped'), findsOneWidget);
    expect((phone.page, running(phone).length), ('abhaConsentDetail', 3));
    phone.server.switches.offline = false;
    await phone.press('Stop sharing');
    await phone.press('Stop');
    expect(find.text('Sharing stopped'), findsOneWidget);
    expect((running(phone).length, over(phone).first['outcome']), (2, 'stopped'));
  });

  testWidgets('Hindi holds for the sheets, the receipt and the next page', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/abha/consents'));
    await phone.press('हिन्दी में देखें');
    await phone.press(RegExp('^Dr. Amita Rao'));
    expect(find.text('सहमति का अनुरोध'), findsOneWidget);
    await phone.press(RegExp('तारीखें बदलें'));
    expect(find.text('कब के रिकॉर्ड?'), findsOneWidget);
    await phone.press('हो गया');
    await phone.press('मना करें');
    await phone.press('रसीद');
    expect(find.text('उद्देश्य'), findsOneWidget);
  });
}
