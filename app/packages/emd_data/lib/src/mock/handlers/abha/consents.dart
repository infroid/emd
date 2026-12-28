import '../../mock_server.dart';
import 'artefacts.dart';
import 'link.dart';

/// Who asks to read the records, who can read them now, and the receipts of what is over.
final Map<String, Handler> abhaConsentHandlers = {
  'listConsentRequests': ifLinked(waitingRequests),
  'getConsentRequest': ifActive(_request),
  'approveConsentRequest': ifActive(_approve),
  'denyConsentRequest': ifActive((c) {
    final request = _request(c);
    c.server.list('listConsentRequests').remove(request);
    return _receipt(c, request, request['from'], 'denied', stamp(c.now));
  }),
  'listConsents': ifLinked(consentsNow),
  'getConsent': ifLinked(_consent),
  'stopConsent': ifLinked((c) => endConsent(c, _consent(c), 'stopped')),
  'listEndedConsents': ifLinked((c) {
    consentsNow(c);
    return c.server.live<Json>('listEndedConsents');
  }),
  'getConsentArtefact': ifLinked((c) => artefactOf(c, _behind(c, c.path['artefactId']))),
  'reportConsent': ifLinked((c) {
    final artefactId = _behind(c, c.body['artefactId'])['artefactId'];
    final reports = c.server.keep('abha.reports', () => <Object?>[])..add(artefactId);
    return {'reference': 'CR-${1041 + reports.length}', 'artefactId': artefactId, 'reportedAt': stamp(c.now)};
  }),
};

/// Nobody can ask while the ABHA is deactivated.
List<Json> waitingRequests(MockCall c) =>
    linkedAbha(c)?['status'] == 'active' ? c.server.list('listConsentRequests') : const [];

/// The consents that work. One that has run out since the last look becomes a receipt first.
List<Json> consentsNow(MockCall c) {
  final all = c.server.list('listConsents');
  for (final consent in [...all]) {
    final endsAt = consent['endsAt'] as String;
    if (DateTime.parse(endsAt).isAfter(c.now)) continue;
    all.remove(consent);
    _receipt(c, consent, consent['to'], 'expired', endsAt);
  }
  return all;
}

/// Ends it now, and the share from the records area that has the same id with it.
Json endConsent(MockCall c, Json consent, String outcome) {
  final at = stamp(c.now), shares = c.server.list('listRecordShares');
  c.server.list('listConsents').remove(consent);
  final share = shares.where((s) => s['id'] == consent['id']).firstOrNull;
  if (share != null) {
    shares.remove(share);
    c.server.keep('stoppedShares', () => <Json>[]).add(share..['stoppedAt'] = at);
  }
  return _receipt(c, consent, consent['to'], outcome, at);
}

Json _request(MockCall c) => c.server.find(waitingRequests(c), c.path['requestId'], 'request_gone');
Json _consent(MockCall c) => c.server.find(consentsNow(c), c.path['consentId'], 'consent_gone');

/// The request or the consent that this record of ABDM is about.
Json _behind(MockCall c, Object? artefactId) => [
  ...waitingRequests(c),
  ...consentsNow(c),
].firstWhere((x) => x['artefactId'] == artefactId, orElse: () => throw const No.notFound('artefact_gone'));

/// Puts a receipt where its time belongs: the newest is on top.
Json _receipt(MockCall c, Json about, Object? to, String outcome, String at) {
  final receipt = <String, dynamic>{
    'id': about['id'],
    'to': to,
    'purpose': about['purpose'],
    'kinds': about['kinds'],
    'outcome': outcome,
    'endedAt': at,
  };
  final all = c.server.list('listEndedConsents');
  final older = all.indexWhere((r) => (r['endedAt'] as String).compareTo(at) <= 0);
  all.insert(older < 0 ? all.length : older, receipt);
  return receipt;
}

/// The person can give less than was asked for, never more.
Object? _approve(MockCall c) {
  final request = _request(c), kinds = c.body['kinds'] as List, days = c.body['accessDays'] as int;
  final dates = c.body['recordDates'] as Json, asked = request['recordDates'] as Json;
  final from = dates['from'] as String, to = dates['to'] as String;
  if (kinds.isEmpty) throw const No('kinds_empty', status: 422);
  if (from.compareTo(to) > 0) throw const No('dates_reversed', status: 422);
  final more =
      !kinds.every((request['kinds'] as List).contains) ||
      from.compareTo(asked['from'] as String) < 0 ||
      to.compareTo(asked['to'] as String) > 0 ||
      days < 1 ||
      days > (request['accessDays'] as int);
  if (more) throw const No('more_than_asked');
  final consents = consentsNow(c);
  c.server.list('listConsentRequests').remove(request);
  final consent = <String, dynamic>{
    'id': c.server.newId('c'),
    'artefactId': c.server.newId('artefact'),
    'to': request['from'],
    'purpose': request['purpose'],
    'kinds': kinds,
    'recordDates': dates,
    'givenAt': stamp(c.now),
    'endsAt': stamp(c.now.add(Duration(days: days))),
    'openings': <Json>[],
  };
  consents.insert(0, consent);
  return consent;
}
