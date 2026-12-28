import '../../mock_server.dart';
import 'finding.dart';
import 'visits.dart';
import 'week.dart';

/// From a held time to a paid visit.
final Map<String, Handler> bookingHandlers = {
  'holdTime': _hold,
  'getVisitOrder': _order,
  'payVisit': _pay,
  'cancelVisitPayment': (c) {
    final order = _order(c), payment = order['payment'] as Json?;
    if (order['visitId'] != null) throw const No('already_paid');
    if (payment?['state'] != 'waiting') throw const No('no_payment_waiting');
    _stop(payment!, 'cancelled');
    return order;
  },
};

/// Every order, the newest last. Two are there from the start, so that their pages open: the one the next visit was paid with, and a held
/// time that waits to be paid.
List<Json> ordersOf(MockCall c) => c.server.keep('visitOrders', () => [_paidOrder(c), _heldOrder(c)]);

Json _paidOrder(MockCall c) {
  final visit = c.server.list('listVisits').firstWhere((v) => v['id'] == '1');
  return c.server.sample('getVisitOrder') as Json..addAll({
    'id': 'vo1',
    'number': 'EMD-471208',
    'visitId': visit['id'],
    for (final same in ['startsAt', 'refundRule', 'payment']) same: visit[same],
  });
}

Json _heldOrder(MockCall c) => c.server.sample('holdTime') as Json..['heldUntil'] = _holdEnd(c);

/// A time is held for 10 minutes.
String _holdEnd(MockCall c) => stamp(c.now.add(const Duration(minutes: 10)));

Json _order(MockCall c) => c.server.find(ordersOf(c), c.path['orderId']);

Object? _hold(MockCall c) {
  final doctor = verified(c, c.body['doctorId']), kind = c.body['kind'], fee = feeOf(doctor, kind);
  final at = kind == 'chat' ? null : takeTime(c, doctor, fee);
  final orders = ordersOf(c);
  final order = {
    'id': c.server.newId('vo'),
    'number': 'EMD-${482912 + orders.length}',
    'doctor': refOf(doctor),
    'kind': kind,
    if (at != null) ...{'startsAt': stamp(at), 'minutes': fee['minutes']},
    'heldUntil': _holdEnd(c),
    'price': _price(c, fee['feePaise'] as int),
    'methods': ['upi', 'card', 'netbanking', if (kind == 'in_person') 'at_clinic'],
    'refundRule': refundRule(at),
  };
  orders.add(order);
  return order;
}

Json _price(MockCall c, int fee) {
  const platform = 4900;
  final insurance = c.server.live<Json>('getPerson')['insurer'] == null ? 0 : 10000;
  return {
    'doctorFeePaise': fee,
    'platformFeePaise': platform,
    'insurancePaise': insurance,
    'totalPaise': fee + platform - insurance,
  };
}

Object? _pay(MockCall c) {
  final order = _order(c), method = c.body['method'];
  _checkPayment(c, order);
  final payment = <String, dynamic>{
    'method': method,
    'state': 'waiting',
    'amountPaise': (order['price'] as Json)['totalPaise'],
    'chargedPaise': 0,
  };
  order['payment'] = payment;
  if (method == 'at_clinic') return order..['visitId'] = openVisit(c, order)['id'];
  payment['payUrl'] = 'https://pay.example.com/${order['number']}';
  payment['expiresAt'] = stamp(c.now.add(const Duration(minutes: 30)));
  c.server.later(const Duration(seconds: 3), () => _bankAnswers(c, order, payment));
  return order;
}

void _checkPayment(MockCall c, Json order) {
  final at = order['startsAt'] as String?, paid = order['payment'] as Json?;
  if (order['visitId'] != null) throw const No('already_paid');
  if (paid?['state'] == 'waiting') throw const No('payment_waiting');
  // Another visit booked over this time ends the hold too.
  final gone = at != null && clashAt(c, DateTime.parse(at), order['minutes'] as int) != null;
  if (gone || isPast(c, order['heldUntil'])) throw const No('hold_expired');
  if (!(order['methods'] as List).contains(c.body['method'])) throw const No('method_not_offered');
  if (order['kind'] != 'in_person' && c.body['remoteConsent'] != true) {
    throw const No('consent_missing', status: 422);
  }
}

/// The money comes through, unless the person stopped the payment. It fails while `bankSaysNo` is on.
void _bankAnswers(MockCall c, Json order, Json payment) {
  if (payment['state'] != 'waiting') return;
  if (c.server.switches.bankSaysNo) return _stop(payment, 'failed');
  _stop(payment, 'paid');
  payment['chargedPaise'] = payment['amountPaise'];
  order['visitId'] = openVisit(c, order)['id'];
}

void _stop(Json payment, String state) => payment
  ..['state'] = state
  ..remove('payUrl')
  ..remove('expiresAt');
