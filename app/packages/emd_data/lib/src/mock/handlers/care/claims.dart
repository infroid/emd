import '../../mock_server.dart';
import 'basics.dart';
import 'files.dart';

final Map<String, Handler> claimsHandlers = {
  'startReimbursement': _startReimbursement,
  'requestPreApproval': _requestPreApproval,
  'sendClaimDocument': _sendDocument,
};

List<Json> _claims(MockCall c) => c.server.list('listClaims');
List<Json> _documents(Json claim) => (claim['documents'] as List).cast<Json>();

Object? _startReimbursement(MockCall c) {
  _checkFilled(c.body, ['title', 'provider', 'amountPaise', 'billFileIds']);
  _policy(c);
  final bills = [
    for (final id in {...c.body['billFileIds'] as List}) takeFile(c, id),
  ];
  final claimed = {
    for (final claim in _claims(c))
      for (final d in _documents(claim)) (d['file'] as Json?)?['id'],
  };
  if (bills.any((b) => claimed.contains(b['id']))) throw const No('bill_already_claimed');
  final title = '${c.body['title']}';
  return _open(
    c,
    // The insurer decides this from the bill. Here the title has to do.
    kind: title.toLowerCase().contains('consult') ? 'outpatient' : 'reimbursement',
    title: title,
    provider: c.body['provider'],
    amountPaise: c.body['amountPaise'],
    steps: ('submitted', 'documents_verified'),
    documents: [
      for (final b in bills) {'id': c.server.newId('doc'), 'kind': 'bill', 'file': b},
    ],
  );
}

Object? _requestPreApproval(MockCall c) {
  _checkFilled(c.body, ['hospitalId', 'treatment', 'plannedOn']);
  final hospitals = (_policy(c)['cashlessHospitals'] as List).cast<Json>();
  final hospital = hospitals.where((h) => h['id'] == c.body['hospitalId']).firstOrNull;
  if (hospital == null) throw const No('hospital_not_cashless');
  final plannedOn = '${c.body['plannedOn']}';
  if (plannedOn.compareTo(day(c)) < 0) throw const No('day_passed');
  final asked = c.server.keep('preApprovals', () => <String>{});
  if (!asked.add('${hospital['id']} $plannedOn')) throw const No('already_requested');
  return _open(
    c,
    kind: 'cashless',
    title: c.body['treatment'],
    provider: hospital['name'],
    steps: ('pre_approval_requested', 'approved'),
  );
}

/// A new claim on top of the list. The first step is done today, the second is what it waits for.
Json _open(
  MockCall c, {
  required String kind,
  required Object? title,
  required Object? provider,
  required (String, String) steps,
  Object? amountPaise,
  List<Json> documents = const [],
}) {
  final claims = _claims(c), today = day(c);
  final claim = <String, dynamic>{
    'id': c.server.newId('clm'),
    'reference': nextReference('CLM', claims, last: 4530),
    'policyId': c.body['policyId'],
    'kind': kind,
    'title': title,
    'provider': provider,
    'amountPaise': ?amountPaise,
    'status': 'in_review',
    'startedOn': today,
    'route': 'nhcx',
    'steps': <Json>[
      {'kind': steps.$1, 'doneOn': today},
      {'kind': steps.$2},
    ],
    'documents': documents,
  };
  claims.insert(0, claim);
  return claim;
}

Object? _sendDocument(MockCall c) {
  final claim = c.server.find(_claims(c), c.path['claimId'], 'claim_not_found');
  if (const {'settled', 'rejected'}.contains(claim['status'])) throw const No('claim_closed');
  final documents = _documents(claim), sent = c.server.keep('sentClaimDocuments', () => <Object?>{});
  final waits = claim['status'] == 'documents_needed';
  final asked = documents.where((d) => d['file'] == null || sent.contains(d['id']));
  final document = asked.where((d) => waits && d['id'] == c.body['documentId']).firstOrNull;
  if (document == null) throw const No('document_not_asked');
  document['file'] = takeFile(c, c.body['fileId']);
  sent.add(document['id']);
  if (documents.any((d) => d['file'] == null)) return claim;
  final steps = (claim['steps'] as List).cast<Json>();
  steps.firstWhere((s) => s['kind'] == 'documents_sent')['doneOn'] = day(c);
  steps.add({'kind': 'documents_verified'});
  return claim..['status'] = 'in_review';
}

/// The policy of the request, if it is in force today.
Json _policy(MockCall c) => c.server
    .list('listInsurancePolicies')
    .firstWhere(
      (p) => p['id'] == c.body['policyId'] && day(c).compareTo('${p['renewsOn']}') <= 0,
      orElse: () => throw const No('policy_not_active'),
    );

void _checkFilled(Json body, List<String> names) {
  final fields = {
    for (final name in names)
      if (_isEmpty(body[name])) name: 'required',
  };
  if (fields.isNotEmpty) throw No.fields(fields);
}

bool _isEmpty(Object? value) => switch (value) {
  null => true,
  String() => value.trim().isEmpty,
  int() => value <= 0,
  List() => value.isEmpty,
  _ => false,
};
