import '../../mock_server.dart';
import 'basics.dart';
import 'files.dart';

/// The nominee, requests about the data, and complaints. The limits in days are for a lawyer to check.
final Map<String, Handler> rightsHandlers = {
  'askForDataCopy': _askForCopy,
  'askForCorrection': (c) {
    checkText(c, 'what');
    return _ask(c, 'correction', days: _limits(c)['dataRequestWithinDays'] as int);
  },
  'setDataNominee': (c) {
    final contact = c.server.find(c.server.list('listContacts'), c.body['contactId'] as String?, 'contact_not_found');
    return _rights(c)..['nominee'] = {'contactId': contact['id'], 'name': contact['name'], 'chosenAt': stamp(c.now)};
  },
  'removeDataNominee': (c) => _rights(c)..remove('nominee'),
  'makeComplaint': _complain,
};

Json _rights(MockCall c) => c.server.live('getDataRights');
Json _limits(MockCall c) => c.server.live('getGrievanceOfficer');
List<Json> _requests(MockCall c) => (_rights(c)['requests'] as List).cast<Json>();

Object? _askForCopy(MockCall c) {
  final kind = '${c.body['kind']}', download = kind == 'download';
  if (_requests(c).any((r) => r['kind'] == kind && r['state'] == 'in_progress')) throw const No('already_in_progress');
  final request = _ask(c, kind, days: download ? 2 : 7), id = 'f-${request['reference']}';
  c.server.later(const Duration(days: 1), () {
    request
      ..['state'] = 'done'
      ..['files'] = [
        fileRef(
          id,
          download ? 'Your data.pdf' : 'Your data, summary.pdf',
          'application/pdf',
          download ? 5324800 : 184320,
        ),
        if (download) fileRef('$id-fhir', 'Your data, FHIR R4.json', 'application/fhir+json', 3993600),
      ];
  });
  return request;
}

Json _ask(MockCall c, String kind, {required int days}) {
  final requests = _requests(c);
  final request = <String, dynamic>{
    'reference': nextReference('DR', requests, last: 4120),
    'kind': kind,
    'state': 'in_progress',
    'askedAt': stamp(c.now),
    'dueOn': day(c, after: days),
  };
  requests.insert(0, request);
  return request;
}

Object? _complain(MockCall c) {
  checkText(c, 'text');
  final complaints = c.server.list('listComplaints'), limits = _limits(c), fileId = c.body['fileId'];
  final complaint = <String, dynamic>{
    'reference': nextReference('GR', complaints, last: 4140),
    'topic': c.body['topic'],
    'text': c.body['text'],
    if (fileId != null) 'file': takeFile(c, fileId),
    'state': 'sent',
    'sentAt': stamp(c.now),
    'confirmBy': stamp(c.now.add(Duration(hours: limits['confirmWithinHours'] as int))),
    'answerBy': day(c, after: limits['answerWithinDays'] as int),
  };
  complaints.insert(0, complaint);
  c.server.later(const Duration(hours: 2), () => complaint['state'] = 'confirmed');
  return complaint;
}
