import 'package:emd_data/mock.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';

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

/// A video visit: only where the switch for visits from a distance is on.
void _remote(MockSwitches s) => s.remoteVisits = true;

void main() {
  testWidgets('from a free time to a booked visit, and the times and the money are the same all the way', (
    tester,
  ) async {
    final phone = await openPhone(tester, const PatientApp(first: '/doctors/rao/book'), change: _remote);
    await phone.press(RegExp('^Tuesday 16'));
    await phone.press(RegExp(r'^10:30.AM'));
    await phone.press(RegExp('^Continue'));
    expect(phone.page, 'payment');
    expect(find.text('Tue 16 Jun, 10:30 AM'), findsOneWidget);
    expect(find.text('₹500'), findsOneWidget);
    await phone.press('Back');
    await phone.press(RegExp('^Continue'));
    expect(_orders(phone), 3, reason: 'the same time is held once');
    await phone.press(RegExp('^I agree'));
    await phone.press(RegExp('^Pay ₹500'));
    await _bank(phone);
    expect(phone.page, 'bookingDone');
    expect(find.text('Video, paid ₹500'), findsOneWidget);
    await phone.press('View appointment');
    expect(phone.page, 'apptDetail');
    await phone.press('Back');
    expect(phone.page, 'appointments');
    await phone.press('Back');
    expect(phone.page, 'doctors');
  });

  testWidgets('without the consent nothing is paid, and two quick presses on Pay are one payment', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _pay), change: _remote);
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
    final phone = await openPhone(tester, const PatientApp(first: _pay), change: (s) => _remote(s..bankSaysNo = true));
    await phone.press(RegExp('^I agree'));
    await phone.press(RegExp('^Pay ₹'));
    await _bank(phone);
    expect(find.text('Nothing was charged'), findsOneWidget);
    expect(find.textContaining('Your time is kept until'), findsOneWidget);
    await tester.ensureVisible(find.text('Card'));
    await phone.press('My bank took it');
    expect(find.text('₹100 a day'), findsOneWidget);
    await phone.press('Close');
    phone.server.switches.bankSaysNo = false;
    await phone.press(RegExp('^Try again'));
    await _bank(phone);
    expect(phone.page, 'bookingDone');
    expect(_orders(phone), 2);
  });

  testWidgets('an answer that got lost claims nothing, and looking again finds the payment', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _pay), change: _remote);
    await phone.press(RegExp('^I agree'));
    phone.server.switches.lostAnswers.add('payVisit');
    await phone.press(RegExp('^Pay ₹'));
    expect(find.text('We do not know yet if you paid'), findsOneWidget);
    expect(find.textContaining('harged'), findsNothing);
    phone.server.switches.lostAnswers.clear();
    await phone.press('Check again');
    expect(find.text('Open your UPI app'), findsOneWidget);
    await _bank(phone);
    expect(phone.page, 'bookingDone');
  });

  testWidgets('offline nothing is paid and the choice stays', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _pay), change: _remote);
    await phone.press(RegExp('^Card'));
    await phone.press(RegExp('^I agree'));
    phone.server.switches.offline = true;
    await phone.press(RegExp('^Pay ₹'));
    expect(find.text('Nothing was sent'), findsOneWidget);
    phone.server.switches.offline = false;
    expect(_order(phone)['payment'], isNull);
    await phone.press(RegExp('^Try again'));
    expect((_order(phone)['payment'] as Map)['method'], 'card');
    await _bank(phone);
    expect(phone.page, 'bookingDone');
  });

  group('the call', () {
    const call = PatientApp(first: '/visits/1/call');
    Future<Phone> joined(WidgetTester tester, {List<String> on = const []}) async {
      final phone = await openPhone(tester, call, change: (s) => _remote(s..anyTime = true));
      for (final what in on) {
        final row = find.ancestor(of: find.text(what), matching: find.byType(EmdRow));
        await tester.tap(find.descendant(of: row, matching: find.byType(EmdSwitch)));
        await phone.wait();
      }
      await phone.press(RegExp('^Join'));
      await _later(phone, const Duration(seconds: 5));
      return phone;
    }

    testWidgets('starts only after the check, with what was allowed there', (tester) async {
      final phone = await joined(tester, on: ['Microphone']);
      expect(find.textContaining(RegExp(r'^0:0\d$')), findsOneWidget);
      expect(find.text('Not recording'), findsOneWidget);
      expect(find.text('Start'), findsNothing);
      expect(find.bySemanticsLabel('Your camera is off'), findsOneWidget);
      await phone.press('End the call');
      expect(find.textContaining('Call ended'), findsOneWidget);
    });

    testWidgets('is recorded only with the consent, and by the person', (tester) async {
      final phone = await joined(tester, on: ['I agree to a recording']);
      expect(find.text('Not recording'), findsOneWidget);
      await phone.press('Start recording');
      expect(find.text('Recording'), findsOneWidget);
      await phone.press('Stop recording');
      expect(find.text('Not recording'), findsOneWidget);
    });

    testWidgets('a lost connection captures nothing, and the call comes back', (tester) async {
      final phone = await joined(tester, on: ['Camera', 'I agree to a recording']);
      await phone.press('Start recording');
      phone.server.switches.offline = true;
      await phone.wait(const Duration(seconds: 2));
      expect(find.text('Reconnecting…'), findsOneWidget);
      expect(find.text('We hold your time for 10 minutes.'), findsOneWidget);
      phone.server.switches.offline = false;
      await _later(phone, const Duration(seconds: 6));
      expect(find.text('Not recording'), findsOneWidget);
      expect(find.bySemanticsLabel('Your camera is on'), findsOneWidget);
    });

    testWidgets('a weak line offers sound only, and captions say that they are automatic', (tester) async {
      final phone = await joined(tester, on: ['Camera']);
      phone.server.switches.delay = MockSwitches.slow;
      await phone.wait(const Duration(seconds: 2));
      expect(find.text('Weak connection'), findsOneWidget);
      await phone.press('Sound only');
      expect(find.bySemanticsLabel('Your camera is off'), findsOneWidget);
      phone.server.switches.delay = Duration.zero;
      await phone.press('More, captions and chat');
      final row = find.ancestor(of: find.text('Captions'), matching: find.byType(EmdRow));
      await tester.tap(find.descendant(of: row, matching: find.byType(EmdSwitch)));
      await phone.press('Close');
      expect(find.textContaining('may contain errors'), findsOneWidget);
    });

    testWidgets('without the check there is no call', (tester) async {
      final phone = await openPhone(
        tester,
        const PatientApp(first: '/visits/1'),
        change: (s) => _remote(s..anyTime = true),
      );
      await phone.press('Join the call');
      await phone.press('Not now');
      expect(phone.page, 'apptDetail');
    });
  });
}
