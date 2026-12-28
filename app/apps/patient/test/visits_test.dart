import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';

const _pay = '/visit-orders/vo4';

/// What the server knows about the order that waits to be paid.
Map<String, dynamic> _order(Phone phone, [String id = 'vo4']) =>
    phone.server.keep<List<Map<String, dynamic>>>('visitOrders', () => []).firstWhere((o) => o['id'] == id);

int _orders(Phone phone) => phone.server.keep<List<Map<String, dynamic>>>('visitOrders', () => []).length;
int _visits(Phone phone) => phone.server.list('listVisits').length;

/// Time goes on for the app and for the server.
Future<void> _later(Phone phone, Duration time) async {
  phone.clock.skip(time);
  await phone.wait(time);
}

/// The bank needs 3 seconds, and the order is asked every 2.
Future<void> _bank(Phone phone) => _later(phone, const Duration(seconds: 5));

void main() {
  testWidgets('from a free time to a booked visit, and the times and the money are the same all the way', (
    tester,
  ) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/rao/book'));
    await phone.press(RegExp('^Tuesday 16'));
    await phone.press(RegExp(r'^10:30.AM'));
    await phone.press(RegExp('^Continue'));
    expect(phone.page, 'payment');
    expect(find.text('Tue 16 Jun, 10:30 AM'), findsOneWidget);
    expect(find.text('₹549'), findsOneWidget);
    await phone.press('Back');
    await phone.press(RegExp('^Continue'));
    expect(_orders(phone), 3, reason: 'the same time is held once');
    await phone.press(RegExp('^I agree'));
    await phone.press(RegExp('^Pay ₹549'));
    await _bank(phone);
    expect(phone.page, 'bookingDone');
    expect(find.text('Video, paid ₹549'), findsOneWidget);
    await phone.press('View appointment');
    expect(phone.page, 'apptDetail');
    await phone.press('Back');
    expect(phone.page, 'appointments');
    await phone.press('Back');
    expect(phone.page, 'doctors');
  });

  testWidgets('without the consent nothing is paid, and two quick presses on Pay are one payment', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _pay));
    final visits = _visits(phone), pay = find.bySemanticsLabel(RegExp('^Pay ₹')).hitTestable();
    await phone.press(RegExp('^Pay ₹'));
    expect(find.text('Tick this first'), findsOneWidget);
    expect(_order(phone)['payment'], isNull);
    await phone.press(RegExp('^I agree'));
    await tester.tap(pay);
    await tester.tap(pay, warnIfMissed: false);
    await phone.wait();
    expect(find.text('Open your UPI app'), findsOneWidget);
    await _bank(phone);
    expect(phone.page, 'bookingDone');
    expect(_visits(phone), visits + 1);
  });

  testWidgets('a refused payment charged nothing, and the next try pays the same order', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _pay), change: (s) => s.bankSaysNo = true);
    await phone.press(RegExp('^I agree'));
    await phone.press(RegExp('^Pay ₹'));
    await _bank(phone);
    expect(find.text('Payment not completed'), findsOneWidget);
    expect(find.textContaining('Nothing was charged'), findsOneWidget);
    await phone.press('Was I charged?');
    expect(find.text('Nothing was charged for this order'), findsOneWidget);
    phone.server.switches.bankSaysNo = false;
    await phone.press(RegExp('^Try again'));
    await _bank(phone);
    expect(phone.page, 'bookingDone');
    expect(_orders(phone), 2);
  });

  testWidgets('an answer that got lost claims nothing, and looking again finds the payment', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _pay));
    await phone.press(RegExp('^I agree'));
    phone.server.switches.lostAnswers.add('payVisit');
    await phone.press(RegExp('^Pay ₹'));
    expect(find.text('No answer yet'), findsOneWidget);
    expect(find.textContaining('harged'), findsNothing);
    phone.server.switches.lostAnswers.clear();
    await phone.press('Check again');
    expect(find.text('Open your UPI app'), findsOneWidget);
    await _bank(phone);
    expect(phone.page, 'bookingDone');
  });

  testWidgets('offline nothing is paid and the choice stays', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _pay));
    await phone.press(RegExp('^Card'));
    await phone.press(RegExp('^I agree'));
    phone.server.switches.offline = true;
    await phone.press(RegExp('^Pay ₹'));
    expect(find.textContaining('You are offline'), findsOneWidget);
    phone.server.switches.offline = false;
    expect(_order(phone)['payment'], isNull);
    await phone.press(RegExp('^Try again'));
    expect((_order(phone)['payment'] as Map)['method'], 'card');
    await _bank(phone);
    expect(phone.page, 'bookingDone');
  });
}
