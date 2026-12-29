import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'booking.dart';
import 'calls.dart';
import 'finding.dart';
import 'messages.dart';
import 'queue.dart';
import 'week.dart';

/// The visits of the person.
final Map<String, Handler> visitHandlers = {
  'listVisits': _list,
  'getVisit': (c) => _shown(c, visitOf(c)),
  'moveVisit': _move,
  'cancelVisit': _cancel,
  'getVisitInvoice': _invoice,
  'getVisitQueue': (c) => queueOf(c, visitOf(c)),
};

/// All visits. One whose time has passed is done.
List<Json> visitsOf(MockCall c) {
  final all = c.server.list('listVisits');
  if (c.server.switches.remoteVisits) c.server.keep('byVideo', () => _byVideo(all));
  for (final visit in all) {
    if (visit['status'] != 'booked' || visit['startsAt'] == null || c.now.isBefore(endOf(visit))) continue;
    final payment = visit['payment'] as Json;
    if (payment['state'] == 'waiting') payment.addAll({'state': 'paid', 'chargedPaise': payment['amountPaise']});
    _close(c, visit, 'done');
  }
  return all;
}

/// The next visit as a call, for when doctors take calls.
bool _byVideo(List<Json> all) {
  for (final visit in all.where((v) => v['id'] == '1')) {
    visit
      ..addAll({
        'minutes': 20,
        'payment': {...visit['payment'] as Json, 'amountPaise': 50000, 'chargedPaise': 50000},
      })
      ..addAll(_timed(visit['kind'] = 'video', startOf(visit)))
      ..removeWhere((key, _) => const ['place', 'location', 'token'].contains(key));
  }
  return true;
}

Json visitOf(MockCall c) => c.server.find(visitsOf(c), c.path['visitId']);
DateTime startOf(Json visit) => DateTime.parse(visit['startsAt'] as String);
DateTime endOf(Json visit) => startOf(visit).add(Duration(minutes: visit['minutes'] as int));

/// Moving and cancelling is free until 2 hours before. A chat has no time, it is free until the doctor answers.
Json refundRule(DateTime? at) => {
  if (at != null) 'freeUntil': stamp(at.subtract(const Duration(hours: 2))),
  'minDays': 3,
  'maxDays': 5,
};

/// Everything that follows from the time. A call opens 15 minutes before it and is held for 10.
Json _timed(Object? kind, DateTime? at) => {
  if (at != null) 'startsAt': stamp(at),
  if (at != null && kind == 'video') ...{
    'joinFrom': stamp(at.subtract(const Duration(minutes: 15))),
    'joinUntil': stamp(at.add(const Duration(minutes: 10))),
  },
  'refundRule': refundRule(at),
};

/// Makes the visit of a paid order. It has the payment of the order, so a refund shows in both.
Json openVisit(MockCall c, Json order) {
  final doctor = order['doctor'] as Json, kind = order['kind'];
  final visit = {
    'id': c.server.newId('visit'),
    'doctor': doctor,
    'kind': kind,
    'status': 'booked',
    if (order['minutes'] != null) 'minutes': order['minutes'],
    if (kind == 'in_person') ...{
      for (final key in const ['place', 'location']) key: doctorOf(c, doctor['id'])[key],
      'token': tokenAt(DateTime.parse(order['startsAt'] as String)),
    },
    'payment': order['payment'],
    ..._timed(kind, DateTime.tryParse('${order['startsAt']}')),
  };
  visitsOf(c).add(visit);
  return visit;
}

/// The visit with what its doctor can see right now, by a share or by an ABHA consent.
Json _shown(MockCall c, Json visit) {
  final id = (visit['doctor'] as Json)['id'];
  final number = (doctorOf(c, id)['registration'] as Json?)?['number'];
  final open = [
    for (final share in c.server.list('listRecordShares'))
      if ((share['doctor'] as Json)['id'] == id) share,
    for (final consent in c.server.list('listConsents'))
      if (((consent['to'] as Json)['registryCheck'] as Json?)?['registrationId'] == number) consent,
  ].where((share) => !isPast(c, share['endsAt'])).toList();
  final ends = [for (final share in open) share['endsAt'] as String]..sort();
  return {
    for (final MapEntry(:key, :value) in visit.entries)
      if (key != 'share') key: value,
    if (open.isNotEmpty)
      'share': {
        'kinds': {for (final share in open) ...share['kinds'] as List}.toList(),
        'until': ends.last,
      },
  };
}

bool isPast(MockCall c, Object? moment) => !DateTime.parse(moment! as String).isAfter(c.now);

Object? _list(MockCall c) {
  final all = visitsOf(c), when = c.ask('when');
  String time(Json visit, String without) => visit['startsAt'] as String? ?? without;
  final coming = [...all.where((v) => v['status'] == 'booked')]..sort((a, b) => time(a, '~').compareTo(time(b, '~')));
  final past = [...all.where((v) => v['status'] != 'booked')]..sort((a, b) => time(b, '').compareTo(time(a, '')));
  final page = pageOf(c, [if (when != 'past') ...coming, if (when != 'upcoming') ...past]);
  return {
    ...page,
    'items': [for (final visit in page['items'] as List<Json>) _shown(c, visit)],
  };
}

Object? _move(MockCall c) {
  final visit = visitOf(c), rule = visit['refundRule'] as Json?;
  if (visit['status'] != 'booked') throw const No('not_upcoming');
  if (visit['kind'] == 'chat') throw const No('no_fixed_time');
  if (isPast(c, rule!['freeUntil'])) throw const No('too_late');
  final doctor = doctorOf(c, (visit['doctor'] as Json)['id']);
  final at = takeTime(c, doctor, {'minutes': visit['minutes']});
  callsOf(c).remove(visit['id']);
  if (visit['kind'] == 'in_person') visit['token'] = tokenAt(at);
  return _shown(c, visit..addAll(_timed(visit['kind'], at)));
}

Object? _cancel(MockCall c) {
  final visit = visitOf(c);
  if (visit['status'] == 'cancelled') return _shown(c, visit);
  if (visit['status'] != 'booked') throw const No('not_upcoming');
  final until = (visit['refundRule'] as Json)['freeUntil'];
  if (until == null ? hasAnswered(c, visit) : isPast(c, until)) throw const No('too_late');
  final payment = visit['payment'] as Json;
  payment.addAll(
    payment['chargedPaise'] == 0
        ? {'state': 'cancelled'}
        : {'state': 'refunded', 'refundDueOn': c.now.indiaDay.add(5).iso},
  );
  _close(c, visit, 'cancelled');
  return _shown(c, visit);
}

/// It is over: nothing to join, to move or to cancel any more.
void _close(MockCall c, Json visit, String status) {
  visit
    ..['status'] = status
    ..removeWhere((key, _) => const {'joinFrom', 'joinUntil', 'refundRule'}.contains(key));
  endCall(c, visit['id']);
}

Object? _invoice(MockCall c) {
  final visit = visitOf(c), id = visit['id'];
  if ((visit['payment'] as Json)['chargedPaise'] == 0) throw const No('invoice_not_ready');
  final order = ordersOf(c).where((o) => o['visitId'] == id).firstOrNull;
  // Most visits of the sample have no order, so their numbers are made up: 471208 and on.
  final number = order?['number'] ?? 'EMD-${471207 + int.parse('$id')}';
  return {
    ...c.server.sample('getVisitInvoice') as Json,
    'id': 'invoice-$id',
    'name': 'Invoice $number.pdf',
    'url': 'https://files.example.com/invoice-$id.pdf',
  };
}
