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

/// Every order of this session, the newest last.
List<Json> ordersOf(MockCall c) => c.server.keep('visitOrders', () => []);
Json _order(MockCall c) => c.server.find(ordersOf(c), c.path['orderId']);

Object? _hold(MockCall c) {
  final doctor = verified(c, c.body['doctorId']), kind = c.body['kind'], fee = feeOf(doctor, kind);
  final at = kind == 'chat' ? null : takeTime(c, doctor, fee);
  final orders = ordersOf(c);
  final order = {
    'id': c.server.newId('vo'),
    'number': 'EMD-${482913 + orders.length}',
    'doctor': refOf(doctor),
    'kind': kind,
    if (at != null) ...{'startsAt': stamp(at), 'minutes': fee['minutes']},
    'heldUntil': stamp(c.now.add(const Duration(minutes: 10))),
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

/// The money comes through, unless the person stopped the payment. It fails while `payVisit` is switched to fail.
void _bankAnswers(MockCall c, Json order, Json payment) {
  if (payment['state'] != 'waiting') return;
  if (c.server.switches.failingCalls.contains('payVisit')) return _stop(payment, 'failed');
  _stop(payment, 'paid');
  payment['chargedPaise'] = payment['amountPaise'];
  order['visitId'] = openVisit(c, order)['id'];
}

void _stop(Json payment, String state) => payment
  ..['state'] = state
  ..remove('payUrl')
  ..remove('expiresAt');
