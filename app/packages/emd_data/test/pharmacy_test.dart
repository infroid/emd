import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _syrup = QuoteItem(productId: 'cetirizine-syrup', medicineId: 'med3');
const _inhaler = QuoteItem(productId: 'salbutamol-100-inhaler', medicineId: 'med5');
const _searched = QuoteItem(productId: 'amlodipine-5-tablet');

void main() {
  late Harness h;
  late PharmacyRepository repo;
  setUp(() {
    h = Harness();
    repo = h.read(pharmacyRepository);
  });

  Future<Order> place(
    RefillQuote quote, {
    String key = 'k',
    String pharmacy = 'maple',
    Handover handover = Handover.delivery,
    String? slot = 'maple-now',
    String? address = 'home',
    PaymentMethod method = PaymentMethod.cash,
    List<String>? papers,
  }) => repo.place(
    PlaceOrderRequest(
      quoteId: quote.id,
      pharmacyId: pharmacy,
      handover: handover,
      slotId: slot,
      addressId: address,
      paymentMethod: method,
      prescriptionIds: papers,
    ),
    key: key,
  );

  Future<Order> order(String id) {
    h.app
      ..listen(orderProvider(id), (_, _) {})
      ..invalidate(orderProvider(id));
    return h.read(orderProvider(id).future);
  }

  Future<List<Order>> orders() async {
    h.app.listen(ordersProvider, (_, _) {});
    return (await h.read(ordersProvider.future)).items;
  }

  test('a refill follows the medicine list', () async {
    expect(await h.load(refillsProvider), hasLength(9));
    final medicines = h.read(medicinesRepository);
    await medicines.setStatus('med1', MedicineStatus.finished);
    await medicines.add(
      const MedicineInput(
        name: 'Amlodipine',
        form: MedicineForm.tablet,
        strength: '5 mg',
        schedule: MedicineSchedule(kind: MedicineScheduleKind.asNeeded),
      ),
      key: 'k',
    );
    h.app.invalidate(refillsProvider);
    final now = await h.load(refillsProvider);
    expect(now.map((r) => r.product.name), isNot(contains('Metformin')));
    expect((now.last.product.name, now.last.prescription), ('Amlodipine', PrescriptionNeed.missing));
  });

  test('a search finds a part of the name, the best match first', () async {
    Future<List<String>> search(String text) async {
      h.app.listen(productsProvider(text), (_, _) {});
      return [for (final p in (await h.read(productsProvider(text).future)).items) p.name];
    }

    expect(await search(' OMEP'), ['Omeprazole', 'Omeprazole']);
    expect(await search('l'), containsAllInOrder(['Latanoprost', 'Lidocaine', 'Salbutamol']));
    expect(await search('xyz'), isEmpty);
  });

  test('the distance is counted from the place, or from home', () async {
    final home = await h.load(pharmaciesProvider(null));
    expect(home.map((p) => (p.id, p.distanceMeters)), [('maple', 800), ('banyan', 1200), ('neem', 2100)]);
    final near = await h.load(pharmaciesProvider((latitude: 12.9336, longitude: 77.6159)));
    expect(near.map((p) => p.id), ['neem', 'banyan', 'maple']);
    expect(near.first.distanceMeters, 0);
    h.server.list('listDeliveryAddresses').clear();
    h.app.invalidate(pharmaciesProvider(null));
    await expectLater(h.load(pharmaciesProvider(null)), refused('place_unknown'));
  });

  test('a quote has the price of each pharmacy, as in the sample', () async {
    final quote = await repo.quote([_syrup, _inhaler]);
    expect(quote.validUntil.difference(h.clock.now()), const Duration(minutes: 30));
    expect(quote.lines.map((l) => l.prescription), [PrescriptionNeed.notNeeded, PrescriptionNeed.onFile]);
    final sample = h.server.sample('quoteRefill') as Map<String, dynamic>;
    expect(quote.offers.map((o) => o.toJson()), [
      for (final o in sample['offers'] as List) PharmacyOffer.fromJson(o as Map<String, dynamic>).toJson(),
    ]);
  });

  test('an order whose answer got lost is there, and the same key finds it', () async {
    final quote = await repo.quote([_syrup]), before = (await orders()).length;
    h.server.switches.lostAnswers.add('placeOrder');
    await expectLater(place(quote), throwsA(isA<TooSlow>()));
    await expectLater(place(quote), throwsA(isA<TooSlow>()));
    h.server.switches.lostAnswers.clear();
    final placed = await place(quote);
    expect((await orders()).map((o) => o.id), contains(placed.id));
    expect(await orders(), hasLength(before + 1));
  });

  test('a prescription on file counts only while its medicine is on the list', () async {
    const again = QuoteItem(productId: 'omeprazole-20-capsule', medicineId: 'med2');
    expect((await repo.quote([again])).lines.single.prescription, PrescriptionNeed.onFile);
    await h.read(medicinesRepository).delete('med2');
    expect((await repo.quote([again])).lines.single.prescription, PrescriptionNeed.missing);
  });

  test('what may not be sold is refused line by line', () async {
    await expectLater(repo.quote(const []), refused('nothing_chosen'));
    await expectLater(
      repo.quote(const [
        _syrup,
        QuoteItem(productId: 'gone'),
        QuoteItem(productId: 'methylphenidate-10-tablet'),
        QuoteItem(productId: 'omeprazole-20-capsule-generic', medicineId: 'med2'),
      ]),
      refused('invalid_fields', {
        'items.1': 'product_gone',
        'items.2': 'not_sold_here',
        'items.3': 'switch_not_approved',
      }),
    );
  });

  test('cash is placed at once, and paid at the door', () async {
    final placed = await place(await repo.quote([_inhaler]), address: 'office');
    expect(placed.status, OrderStatus.checkingPrescription);
    expect(placed.payment.state, PaymentState.waiting);
    expect(placed.prescriptionShare?.recipient, 'Maple Pharmacy');
    expect((await orders()).map((o) => o.id), [placed.id, 'ord1', 'ord0']);
    expect((await h.load(deliveryAddressesProvider)).first.id, 'office');
    await expectLater(h.load(orderInvoiceProvider(placed.id)), refused('invoice_not_ready'));

    h.clock.skip(const Duration(minutes: 25));
    final coming = await order(placed.id);
    expect(coming.status, OrderStatus.outForDelivery);
    expect(coming.handoverCode, isNotNull);
    expect(coming.rider?.phone, isNotNull);
    h.app.invalidate(orderInvoiceProvider(placed.id));
    expect((await h.load(orderInvoiceProvider(placed.id))).name, '${placed.number}.pdf');

    h.clock.skip(const Duration(minutes: 20));
    final there = await order(placed.id);
    expect(there.status, OrderStatus.delivered);
    expect(there.payment.state, PaymentState.paid);
    expect(there.handoverCode, isNull);
    expect(there.rider?.phone, isNull);
    expect(there.steps.map((s) => s.at), everyElement(isNotNull));
  });

  test('the first UPI payment times out, the second one goes through for the same order', () async {
    final first = await place(await repo.quote([_inhaler]), method: PaymentMethod.upi);
    expect(first.status, OrderStatus.awaitingPayment);
    expect(first.payment.payUrl, startsWith('upi://pay?'));
    expect((await orders()).map((o) => o.id), isNot(contains(first.id)));
    await expectLater(repo.pay(first.id, PaymentMethod.upi, key: 'p1'), refused('payment_waiting'));

    h.clock.skip(const Duration(seconds: 4));
    expect((await order(first.id)).payment.failure, OrderPaymentFailure.timedOut);
    final second = await repo.pay(first.id, PaymentMethod.upi, key: 'p2');
    expect((second.id, second.number), (first.id, first.number));
    expect(second.payment.state, PaymentState.waiting);

    h.clock.skip(const Duration(seconds: 3));
    final paid = await order(first.id);
    expect(paid.status, OrderStatus.checkingPrescription);
    expect(paid.payment.state, PaymentState.paid);
    expect((await orders()).first.id, first.id);
    await expectLater(repo.pay(first.id, PaymentMethod.card, key: 'p3'), refused('already_paid'));
  });

  test('a payment that comes through shows by itself, also in the lists', () async {
    final placed = await place(await repo.quote([_inhaler]), method: PaymentMethod.card);
    expect((await order(placed.id)).status, OrderStatus.awaitingPayment);
    expect(await orders(), hasLength(2));
    h.app.listen(activityProvider, (_, _) {});
    await h.read(activityProvider.future);
    final paid = Completer<void>();
    h.app.listen(orderProvider(placed.id), (_, now) {
      if (now.value?.status == OrderStatus.checkingPrescription && !paid.isCompleted) paid.complete();
    });
    h.clock.skip(const Duration(seconds: 3));
    await paid.future;
    expect(await orders(), hasLength(3));
    expect((await h.read(activityProvider.future)).items.first.about?.id, placed.id);
  });

  test('an order that nobody pays ends with its quote', () async {
    final placed = await place(await repo.quote([_inhaler]), method: PaymentMethod.upi);
    h.clock.skip(const Duration(minutes: 31));
    final over = await order(placed.id);
    expect((over.status, over.cancelReason), (OrderStatus.cancelled, OrderCancelReason.notPaid));
    expect((await orders()).map((o) => o.id), ['ord1', 'ord0']);
    await expectLater(repo.pay(placed.id, PaymentMethod.card, key: 'p'), refused('order_expired'));
  });

  test('a pickup waits at the counter, and takes no cash', () async {
    final quote = await repo.quote([_syrup]);
    Future<Order> pickup(PaymentMethod method, [String pharmacy = 'maple']) =>
        place(quote, handover: Handover.pickup, slot: null, address: null, method: method, pharmacy: pharmacy);
    await expectLater(pickup(PaymentMethod.cash), refused('method_not_offered'));
    await expectLater(pickup(PaymentMethod.card, 'online'), refused('method_not_offered'));

    final placed = await pickup(PaymentMethod.card);
    h.clock.skip(const Duration(seconds: 3));
    // A syrup without a prescription has nothing to check, and no prescription goes along.
    final paid = await order(placed.id);
    expect(paid.status, OrderStatus.packing);
    expect(paid.steps.map((s) => s.kind), isNot(contains(OrderStepKind.prescriptionChecked)));
    expect(paid.prescriptionShare, isNull);
    h.clock.skip(const Duration(minutes: 20));
    final ready = await order(placed.id);
    expect(ready.status, OrderStatus.readyToCollect);
    expect(ready.handoverCode, isNotNull);
  });

  test('a missing prescription has to be uploaded first', () async {
    final quote = await repo.quote([_searched]);
    expect(quote.lines.single.prescription, PrescriptionNeed.missing);
    await expectLater(place(quote), refused('prescription_needed'));
    await expectLater(place(quote, papers: ['made-up']), refused('prescription_needed'));

    Future<OrderPrescription> upload(int bytes, String mime) =>
        repo.uploadPrescription(List.filled(bytes, 0), name: 'my paper.jpg', mime: mime);
    await expectLater(upload(10 * 1024 * 1024 + 1, 'image/jpeg'), refused('file_too_big'));
    await expectLater(upload(10, 'image/gif'), refused('file_type_not_accepted'));
    final paper = await upload(1200, 'image/jpeg');
    expect((paper.file.name, paper.file.bytes), ('my paper.jpg', 1200));
    expect((await place(quote, papers: [paper.id])).status, OrderStatus.checkingPrescription);
  });

  test('an order needs stock, an address, and a window that has not begun', () async {
    final quote = await repo.quote([_searched, _syrup]);
    await expectLater(place(quote, pharmacy: 'banyan', slot: 'banyan-now'), refused('out_of_stock'));
    await expectLater(place(quote, slot: 'maple-mon-08'), refused('slot_gone'));
    await expectLater(place(quote, address: 'moon'), refused('address_not_served'));

    // 5:50 PM in India, then 6:05 PM.
    h.clock.skip(const Duration(hours: 4, minutes: 45));
    final evening = await repo.quote([_syrup]);
    h.clock.skip(const Duration(minutes: 15));
    await expectLater(place(evening, slot: 'maple-fri-18'), refused('slot_gone'));
    final placed = await place(evening, slot: 'maple-fri-20');
    expect(placed.expectedAt, placed.slot?.to);
    h.clock.skip(const Duration(hours: 3));
    expect((await order(placed.id)).status, OrderStatus.outForDelivery);
  });

  test('a quote holds for 30 minutes', () async {
    final quote = await repo.quote([_syrup]);
    h.clock.skip(const Duration(minutes: 31));
    await expectLater(place(quote), refused('quote_expired'));
  });

  test('the same key never makes a second order', () async {
    final quote = await repo.quote([_syrup]);
    final first = await place(quote), again = await place(quote);
    expect(again.id, first.id);
    expect(await orders(), hasLength(3));
  });

  test('an unknown order is not found', () async {
    await expectLater(order('ord9'), refused('order_not_found'));
    await expectLater(repo.pay('ord9', PaymentMethod.upi, key: 'k'), refused('order_not_found'));
    await expectLater(h.load(orderInvoiceProvider('ord9')), refused('order_not_found'));
  });
}
