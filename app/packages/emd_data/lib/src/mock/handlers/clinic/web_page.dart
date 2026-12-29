import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'day.dart';

/// What people reach without the app: the booking page of the clinic, and the visit behind a scanned code.
final Map<String, Handler> webPageHandlers = {
  'getBookingPage': _page,
  'bookFromPage': _book,
  'cancelPageBooking': _cancel,
  'makeVisitCode': _makeCode,
  'openVisitCode': _openCode,
};

Json _page(MockCall c) {
  final page = c.server.live<Json>('getBookingPage');
  return page
    ..['freeTimes'] = [
      for (final t in page['freeTimes'] as List)
        if (c.now.isBefore(DateTime.parse(t as String))) t,
    ];
}

Map<String, Json> _bookings(MockCall c) => c.server.keep('pageBookings', () => {});
final _phone = RegExp(r'^\+91[6-9]\d{9}$');

Object? _book(MockCall c) {
  final {'startsAt': time, 'name': name, 'phone': phone} = c.body;
  final page = _page(c), free = page['freeTimes'] as List;
  final wrong = {if (words(name).isEmpty) 'name': 'required', if (!_phone.hasMatch('$phone')) 'phone': 'invalid'};
  if (wrong.isNotEmpty) throw No.fields(wrong);
  final startsAt = stamp(DateTime.parse('$time'));
  if (!free.contains(startsAt)) throw const No('time_taken');
  free.remove(startsAt);
  final fee = page['feePaise'], today = DateTime.parse(startsAt).indiaDay.iso == dayOf(c)['date'];
  final place = today
      ? queueUp(c, {
          'startsAt': startsAt,
          'name': words(name),
          'bookedBy': 'website',
          'fee': {'amountPaise': fee, 'state': 'waiting'},
          'here': false,
        })
      : null;
  final id = '${place?['id'] ?? c.server.newId('pb')}';
  return _bookings(c)[id] = {'id': id, 'startsAt': startsAt, 'feePaise': fee};
}

Object? _cancel(MockCall c) {
  final booking = _bookings(c)[c.path['bookingId']] ?? (throw const No.notFound('booking_not_found'));
  if (booking['cancelledAt'] != null) return booking;
  jsons(dayOf(c)['queue']).removeWhere((v) => v['id'] == booking['id']);
  (_page(c)['freeTimes'] as List)
    ..add(booking['startsAt'])
    ..sort();
  return booking..['cancelledAt'] = stamp(c.now);
}

const _codeHolds = Duration(hours: 24), _mostTries = 3;

/// The codes that still open something. The one of the samples is there from the start.
Map<String, Json> _codes(MockCall c) => c.server.keep(
  'visitCodes',
  () => {
    '7K2M9Q': {'visitId': 'v-sunita', 'until': stamp(c.now.add(_codeHolds)), 'tries': 0},
  },
);

Object? _makeCode(MockCall c) {
  final visit = visitOf(c), until = stamp(c.now.add(_codeHolds)), code = c.server.newId('code');
  if (visit['signedAt'] == null) throw const No('not_signed');
  _codes(c)
    ..removeWhere((_, known) => known['visitId'] == visit['id'])
    ..[code] = {'visitId': visit['id'], 'until': until, 'tries': 0};
  final address = Uri.parse('${(c.server.sample('makeVisitCode') as Json)['url']}');
  return {'url': '${address.replace(path: '/v/$code')}', 'until': until};
}

Object? _openCode(MockCall c) {
  final codes = _codes(c), known = codes[c.path['code']];
  if (known == null || !c.now.isBefore(DateTime.parse(known['until'] as String))) throw const No('code_ended');
  final age = visitsOf(c)[known['visitId']]?['age'] as int?,
      turned = c.now.indiaDay.year - (c.body['birthYear'] as int);
  // Whose age nobody wrote down cannot be checked here. The real server knows the year or gives no code.
  if (age != null && turned != age && turned != age + 1) {
    final tries = known['tries'] = (known['tries'] as int) + 1;
    if (tries >= _mostTries) codes.remove(c.path['code']);
    throw No(tries >= _mostTries ? 'code_ended' : 'wrong_year');
  }
  codes.remove(c.path['code']);
  return {'visitId': known['visitId']};
}
