import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/features/pharmacy/pharmacy_controller.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';

const _checkout = '/pharmacy/checkout?items=med1,med2&pharmacy=maple';

/// Every order the server has, the ones that are not paid too.
List<Map<String, dynamic>> _orders(Phone phone) => phone.server.list('listOrders');

Future<void> _choose(Phone phone, String row, String option) async {
  await phone.press(RegExp(row));
  await phone.press(RegExp(option));
}

/// Time goes on for the app and for the server.
Future<void> _later(Phone phone, Duration time) async {
  phone.clock.skip(time);
  await phone.wait(time);
}

void main() {
  testWidgets('the cart ticks what is low and not on its way, and the pharmacy that was picked stays', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/pharmacy'));
    await phone.press('Order 3 refills');
    final cart = phone.memory.read(cartProvider('')).requireValue;
    expect(cart.chosen.map((l) => l.product.name), ['Cetirizine', 'Latanoprost', 'Salbutamol']);
    expect(find.text('Metformin'), findsNothing, reason: 'it is on its way');
    await phone.press(RegExp('^Cetirizine'));
    expect(find.text('Choose a pharmacy, ₹730'), findsOneWidget);
    await phone.press(RegExp('Choose a pharmacy'));
    await phone.press(RegExp('^Banyan'));
    await phone.press(RegExp('Go to payment'));
    expect(find.text('To Banyan Pharmacy'), findsOneWidget);
  });

  testWidgets('"Order refill" ticks only the medicine that was pressed', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/medicines/med2'));
    await phone.press('Order refill');
    expect(phone.memory.read(cartProvider('med2')).requireValue.chosen.map((l) => l.product.name), ['Omeprazole']);
    expect(find.text('3 more run low'), findsOneWidget);
  });

  testWidgets('what is on its way is not ticked again', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/medicines/med1'));
    await phone.press('Order refill');
    expect(phone.memory.read(cartProvider('med1')).requireValue.chosen, isEmpty);
    expect(find.text('Already on its way'), findsOneWidget);
  });

  testWidgets('a medicine that no pharmacy can send says so', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    const own = MedicineInput(
      name: 'Grandma drops',
      form: MedicineForm.syrup,
      strength: '5 mg/5 mL',
      schedule: MedicineSchedule(kind: MedicineScheduleKind.asNeeded),
    );
    final adding = phone.memory.read(medicinesRepository).add(own, key: 'k');
    await phone.wait();
    tester.element(find.byType(EmdPage).last).open('refillCart', {'add': (await adding).id});
    await phone.wait();
    expect(find.text("Grandma drops can't be ordered here"), findsOneWidget);
  });

  testWidgets('two quick presses on Pay place one order, and it is not to be left backwards', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/pharmacy'));
    await phone.press('Order 3 refills');
    await phone.press(RegExp('Choose a pharmacy'));
    await phone.press(RegExp('Go to payment'));
    await _choose(phone, 'Change how you pay', '^Cash');
    final before = _orders(phone).length, pay = find.bySemanticsLabel(RegExp('^Order, pay')).hitTestable();
    await tester.tap(pay);
    await tester.tap(pay, warnIfMissed: false);
    await phone.wait();
    expect(_orders(phone).length, before + 1);
    expect(phone.page, 'orderDone');
    expect(find.text('due on delivery'), findsOneWidget);
    await phone.press('Track the order');
    await phone.press('Back');
    expect(phone.page, 'pharmacy', reason: 'the cart and the payment are done');
  });

  testWidgets('an answer that got lost claims nothing, and asking again finds the same order', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _checkout));
    await _choose(phone, 'Change how you pay', '^Cash');
    final before = _orders(phone).length;
    phone.server.switches.lostAnswers.add('placeOrder');
    await phone.press(RegExp('^Order, pay'));
    expect(find.textContaining('No answer yet'), findsOneWidget);
    expect(find.textContaining(RegExp('Nothing was|charged')), findsNothing);
    await phone.press('Check again');
    expect(find.textContaining('No answer yet'), findsOneWidget);
    phone.server.switches.lostAnswers.clear();
    await phone.press('Check again');
    expect(phone.page, 'orderDone');
    expect(_orders(phone).length, before + 1);
  });

  testWidgets('offline nothing is claimed, and the same order goes out later', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _checkout));
    final before = _orders(phone).length;
    phone.server.switches.offline = true;
    await phone.press(RegExp(r'^Pay ₹'));
    expect(find.text('Nothing was sent'), findsOneWidget);
    expect(find.textContaining('charged'), findsNothing);
    phone.server.switches.offline = false;
    await phone.press(RegExp('^Try again, '));
    expect(find.text('Open your UPI app'), findsOneWidget);
    expect(_orders(phone).length, before + 1);
  });

  group('an order can be cancelled', () {
    Future<Phone> placed(WidgetTester tester) async {
      final phone = await openPhone(tester, const PatientApp(first: _checkout));
      await _choose(phone, 'Change how you pay', '^Cash');
      await phone.press(RegExp('^Order, pay'));
      await phone.press('Track the order');
      expect(phone.page, 'orderTrack');
      return phone;
    }

    Future<void> cancel(WidgetTester tester, Phone phone) async {
      await phone.press('Cancel this order');
      expect(find.text('Cancel this order?'), findsOneWidget);
      await tester.tap(find.text('Cancel this order').last);
      await phone.wait();
    }

    testWidgets('until it leaves the pharmacy, after one question', (tester) async {
      final phone = await placed(tester);
      await phone.press('Cancel this order');
      await phone.press('Keep it');
      expect(find.text('Cancel this order'), findsOneWidget);
      await cancel(tester, phone);
      expect(_orders(phone).where((o) => o['cancelReason'] == 'by_person'), hasLength(1));
      expect(find.text('You cancelled it.'), findsOneWidget);
      expect(find.text('Cancel this order'), findsNothing);
    });

    testWidgets('and not after', (tester) async {
      final phone = await placed(tester);
      phone.clock.skip(const Duration(days: 2));
      await cancel(tester, phone);
      expect(find.textContaining('It has left the pharmacy'), findsOneWidget);
      expect(_orders(phone).where((o) => o['cancelReason'] == 'by_person'), isEmpty);
    });
  });

  testWidgets('a UPI payment nobody approved was not charged, and the next try pays the same order', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: _checkout));
    final before = _orders(phone).length;
    await phone.press(RegExp(r'^Pay ₹'));
    expect(find.text('Open your UPI app'), findsOneWidget);
    await _later(phone, const Duration(seconds: 5));
    expect(find.text('Nothing was charged'), findsOneWidget, reason: 'the server says so');
    expect(find.bySemanticsLabel(RegExp('^Card')), findsOneWidget, reason: 'another way is one tap');
    await phone.press(RegExp('^Try again'));
    await _later(phone, const Duration(seconds: 3));
    expect(phone.page, 'orderDone');
    expect(find.text('paid'), findsOneWidget);
    expect(_orders(phone).length, before + 1);
  });

  testWidgets('who leaves while the bank is asked comes back to the same order', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/pharmacy/choose?items=med1,med2'));
    await phone.press(RegExp('Go to payment'));
    final before = _orders(phone).length;
    await phone.press(RegExp(r'^Pay ₹'));
    await phone.wait(const Duration(seconds: 5));
    await phone.press('Back');
    expect(phone.page, 'pharmacyPick');
    await phone.press(RegExp('Go to payment'));
    expect(find.text('Open your UPI app'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Pay ₹')), findsNothing);
    expect(_orders(phone).length, before + 1);
  });

  testWidgets('a pharmacy that only delivers gives way when the person collects it', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/pharmacy/choose?items=med2,med7&pharmacy=online'));
    expect(find.text('delivery only'), findsOneWidget);
    await phone.press('I collect it');
    await phone.press(RegExp('Go to payment'));
    expect(find.text('Collect with your code'), findsOneWidget);
    expect(find.textContaining('delivery'), findsNothing);
  });

  testWidgets('a medicine without a prescription on file waits for one, and a pharmacy that ran out is no choice', (
    tester,
  ) async {
    final phone = await openPhone(tester, const PatientApp());
    final adding = phone.memory
        .read(medicinesRepository)
        .add(
          const MedicineInput(
            name: 'Amlodipine',
            form: MedicineForm.tablet,
            strength: '5 mg',
            schedule: MedicineSchedule(kind: MedicineScheduleKind.asNeeded),
          ),
          key: 'k',
        );
    await phone.wait();
    tester.element(find.byType(EmdPage).last).open('refillCart', {'add': (await adding).id});
    await phone.wait();
    await phone.press(RegExp('Choose a pharmacy'));
    expect(phone.page, 'refillCart');
    await phone.wait(const Duration(seconds: 5));
    await tester.ensureVisible(find.text('Add the prescription'));
    await phone.press(RegExp('Add the prescription'));
    await phone.press('Take a photo');
    expect(find.text('Prescription added'), findsOneWidget);
    await phone.press(RegExp('Choose a pharmacy'));
    await tester.tap(find.text('Not all in stock'));
    await phone.press(RegExp('Go to payment'));
    expect(find.text('To Maple Pharmacy'), findsOneWidget);
    await _choose(phone, 'Change how you pay', '^Cash');
    await phone.press(RegExp('^Order, pay'));
    expect(phone.page, 'orderDone');
  });

  testWidgets('a medicine is not switched without a record that says it is the same', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/pharmacy/cart?add=med2&generic=true'));
    expect(find.text('This needs your prescriber'), findsOneWidget);
    await phone.press('Switch to this');
    expect(find.text('This needs your prescriber'), findsOneWidget, reason: 'the button is off');
    await phone.press('Cancel');
    expect(phone.page, 'refillCart');
  });

  testWidgets('the rider is one press away', (tester) async {
    final phone = await openPhone(tester, const PatientApp(first: '/orders/ord1'));
    await phone.press(RegExp('^Call '));
    final tools = phone.memory.read(phoneToolsProvider) as PretendPhone;
    expect(tools.done.single, contains('would call'));
  });
}
