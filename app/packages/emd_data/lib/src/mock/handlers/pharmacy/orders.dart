import '../../mock_server.dart';
import 'quotes.dart';

/// Orders, their payment, and their way to the person.
final Map<String, Handler> orderHandlers = {
  'listOrders': (c) {
    final placed = _all(c).where((o) => o['status'] != 'awaiting_payment' && o['cancelReason'] != 'not_paid');
    return {
      'items': [...placed.where(_live), ...placed.where((o) => !_live(o))],
    };
  },
  'getOrder': _order,
  'placeOrder': _place,
  'payOrder': _payAgain,
  'getOrderInvoice': _invoice,
  'cancelOrder': _cancel,
};

/// The newest first. The ones that are not paid are in here too.
List<Json> _all(MockCall c) => c.server.list('listOrders');
Json _order(MockCall c) => c.server.find(_all(c), c.path['orderId'], 'order_not_found');
bool _live(Json order) => !const {'delivered', 'collected', 'cancelled'}.contains(order['status']);

List<Json> _items(Json of, String name) => (of[name] as List).cast<Json>();
DateTime _time(Object? stamp) => DateTime.parse(stamp! as String);
bool _needsCheck(Json of) => _items(of, 'lines').any((l) => needsPrescription(l['product'] as Json));

Object? _place(MockCall c) {
  final quote = quotes(c)[c.body['quoteId']];
  if (quote == null || c.now.isAfter(_time(quote['validUntil']))) throw const No('quote_expired');
  final offer = _offer(c, quote), handover = c.body['handover'] as String, method = c.body['paymentMethod'] as String;
  final addresses = c.server.list('listDeliveryAddresses');
  final slot = handover == 'delivery' ? _slot(c, offer) : null;
  final address = addresses.where((a) => a['id'] == c.body['addressId']).firstOrNull;
  if (slot != null && address == null) throw const No('address_not_served');
  _checkPapers(c, quote);
  // One that only delivers has no pickup in its offer.
  final deal = offer[handover] as Json?;
  if (deal == null || !paymentMethods[handover]!.contains(method)) throw const No('method_not_offered');

  final order = _newOrder(c, quote, offer, deal);
  if (slot != null && address != null) {
    order.addAll({'slot': slot, 'address': address});
    // The one that was used last comes first.
    addresses
      ..remove(address)
      ..insert(0, address);
  }
  _all(c).insert(0, order);
  c.server.later(_time(quote['validUntil']).difference(c.now), () => _giveUp(order));
  // The first UPI try gets no answer, so that a tester sees that too. Every other payment comes through.
  _pay(c, order, method, comesThrough: method != 'upi');
  return order;
}

Json _offer(MockCall c, Json quote) {
  final all = _items(quote, 'offers');
  final offer = all.where((o) => (o['pharmacy'] as Json)['id'] == c.body['pharmacyId']).firstOrNull;
  if (offer == null || _items(offer, 'lines').any((l) => l['inStock'] == false)) throw const No('out_of_stock');
  return offer;
}

/// A window that has begun is gone.
Json _slot(MockCall c, Json offer) {
  final slot = _items(offer['delivery'] as Json, 'slots').where((s) => s['id'] == c.body['slotId']).firstOrNull;
  if (slot == null || !_time(slot['from'] ?? slot['to']).isAfter(c.now)) throw const No('slot_gone');
  return slot;
}

void _checkPapers(MockCall c, Json quote) {
  if (_items(quote, 'lines').every((l) => l['prescription'] != 'missing')) return;
  final papers = c.body['prescriptionIds'] as List? ?? const [];
  if (papers.isEmpty || !uploads(c).containsAll(papers)) throw const No('prescription_needed');
}

Json _newOrder(MockCall c, Json quote, Json offer, Json deal) {
  final pharmacy = offer['pharmacy'] as Json, prices = _items(offer, 'lines');
  final kinds = [
    'placed',
    if (_needsCheck(quote)) 'prescription_checked',
    'packed',
    ...deal['readyAt'] == null ? ['out_for_delivery', 'delivered'] : ['ready_to_collect', 'collected'],
  ];
  return {
    'id': c.server.newId('ord'),
    'number': 'EMD-${4180 + _all(c).length}',
    'status': 'awaiting_payment',
    'pharmacy': {'id': pharmacy['id'], 'name': pharmacy['name'], 'branch': ?pharmacy['branch']},
    'handover': c.body['handover'],
    'expectedAt': ?deal['readyAt'],
    'steps': [
      for (final kind in kinds) <String, dynamic>{'kind': kind},
    ],
    'lines': [
      for (final (i, line) in _items(quote, 'lines').indexed)
        {'medicineId': ?line['medicineId'], 'product': line['product'], 'pricePaise': prices[i]['pricePaise']},
    ],
    'bill': deal['bill'],
  };
}

Object? _payAgain(MockCall c) {
  final order = _order(c), method = c.body['method'] as String;
  if (order['cancelReason'] == 'not_paid') throw const No('order_expired');
  if ((order['payment'] as Json)['state'] == 'waiting') throw const No('payment_waiting');
  if (order['status'] != 'awaiting_payment') throw const No('already_paid');
  if (!paymentMethods[order['handover']]!.contains(method)) throw const No('method_not_offered');
  _pay(c, order, method, comesThrough: true);
  return order;
}

/// Free until it leaves the pharmacy. The money goes back by itself.
Object? _cancel(MockCall c) {
  final order = _order(c), payment = order['payment'] as Json;
  if (order['cancelReason'] == 'by_person') return order;
  if (!const {'checking_prescription', 'packing'}.contains(order['status'])) throw const No('too_late');
  order
    ..addAll({
      'status': 'cancelled',
      'cancelReason': 'by_person',
      'payment': {'method': payment['method'], 'state': payment['state'] == 'paid' ? 'refunded' : 'cancelled'},
    })
    ..remove('expectedAt');
  for (final step in _items(order, 'steps')) {
    step.remove('expectedAt');
  }
  return order;
}

void _pay(MockCall c, Json order, String method, {required bool comesThrough}) {
  if (method == 'cash') {
    order['payment'] = {'method': method, 'state': 'waiting'};
    return _accept(c, order);
  }
  final wait = comesThrough ? const Duration(milliseconds: 2400) : const Duration(seconds: 4);
  order['payment'] = {
    'method': method,
    'state': 'waiting',
    'payUrl': _payUrl(order, method),
    'expiresAt': stamp(c.now.add(comesThrough ? const Duration(minutes: 5) : wait)),
  };
  c.server.later(wait, () {
    if (order['status'] != 'awaiting_payment') return;
    final paid = comesThrough && !c.server.switches.bankSaysNo;
    order['payment'] = {
      'method': method,
      'state': paid ? 'paid' : 'failed',
      if (!paid) 'failure': comesThrough ? 'declined' : 'timed_out',
    };
    if (paid) _accept(c, order);
  });
}

String _payUrl(Json order, String method) {
  if (method == 'card') return 'https://pay.example.com/${order['number']}';
  final pharmacy = order['pharmacy'] as Json, name = Uri.encodeComponent(pharmacy['name'] as String);
  final rupees = (((order['bill'] as Json)['totalPaise'] as int) / 100).toStringAsFixed(2);
  return 'upi://pay?pa=${pharmacy['id']}@example&pn=$name&am=$rupees&cu=INR&tr=${order['number']}';
}

/// The quote has ended without a payment. Money that still arrives is sent back.
void _giveUp(Json order) {
  if (order['status'] != 'awaiting_payment') return;
  final payment = order['payment'] as Json;
  order.addAll({
    'status': 'cancelled',
    'cancelReason': 'not_paid',
    if (payment['state'] == 'waiting') 'payment': {'method': payment['method'], 'state': 'cancelled'},
  });
}

/// The pharmacy has the order. From here it moves on by itself, to the door or until it can be collected.
void _accept(MockCall c, Json order) {
  final now = c.now, slot = order['slot'] as Json?, soonest = now.add(const Duration(minutes: 15));
  final promised = _time(slot?['to'] ?? order['expectedAt']), end = promised.isAfter(soonest) ? promised : soonest;
  final left = end.difference(now), half = left * 0.5, hour = const Duration(hours: 1);
  final pharmacy = (order['pharmacy'] as Json)['name'];
  final next = {
    if (_needsCheck(order)) 'prescription_checked': now.add(const Duration(minutes: 5)),
    'packed': now.add(left * 0.4),
    if (slot != null) 'out_for_delivery': end.subtract(half < hour ? half : hour),
    slot == null ? 'ready_to_collect' : 'delivered': end,
  };
  order['expectedAt'] = stamp(end);
  if (_needsCheck(order)) order['prescriptionShare'] = prescriptionShare(now, pharmacy);
  _reach(c, order, 'placed', now);
  for (final MapEntry(key: kind, value: at) in next.entries) {
    _step(order, kind)['expectedAt'] = stamp(at);
    c.server.later(at.difference(now), () => _reach(c, order, kind, at));
  }
  c.server.list('listActivity').insert(0, {
    'id': c.server.newId('a'),
    'kind': 'refill_requested',
    'at': stamp(now),
    'about': {'kind': 'order', 'id': order['id']},
    'who': pharmacy,
    'medicine': (_items(order, 'lines').first['product'] as Json)['name'],
  });
}

Json _step(Json order, String kind) => _items(order, 'steps').firstWhere((s) => s['kind'] == kind);

void _reach(MockCall c, Json order, String kind, DateTime at) {
  if (order['status'] == 'cancelled') return;
  _step(order, kind)
    ..remove('expectedAt')
    ..['at'] = stamp(at);
  order['status'] = switch (kind) {
    'placed' when _needsCheck(order) => 'checking_prescription',
    'placed' || 'prescription_checked' || 'packed' => 'packing',
    _ => kind,
  };
  switch (kind) {
    case 'out_for_delivery':
      final rider = (c.server.sample('getOrder') as Json)['rider'];
      order.addAll({'handoverCode': '4471', 'rider': rider});
    case 'ready_to_collect':
      order
        ..['handoverCode'] = '8260'
        ..remove('expectedAt');
    case 'delivered':
      order.removeWhere((k, _) => const {'handoverCode', 'expectedAt'}.contains(k));
      // Nobody can call the rider any more, and the one who paid at the door has paid.
      (order['rider'] as Json).removeWhere((k, _) => const {'plate', 'phone'}.contains(k));
      (order['payment'] as Json)['state'] = 'paid';
  }
}

Object? _invoice(MockCall c) {
  final order = _order(c), id = 'invoice-${order['id']}', name = '${order['number']}.pdf';
  if (_step(order, 'packed')['at'] == null) throw const No('invoice_not_ready');
  final url = 'https://files.example.com/$id/$name';
  return {'id': id, 'name': name, 'mime': 'application/pdf', 'bytes': 84200, 'url': url};
}
