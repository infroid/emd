import '../../mock_server.dart';
import 'basics.dart';
import 'files.dart';

final Map<String, Handler> supportHandlers = {
  'listSupportMessages': _messages,
  'sendSupportMessage': _send,
  'askForSupportCall': _askForCall,
};

/// The prepared answers of the support team, one for each topic.
const _replies = {
  'sos': 'If you need help now, call 112. Nobody watches this chat for emergencies. What went wrong with the SOS?',
  'records': 'Records come from the hospital or lab that made them. Which record is this about?',
  'visit': 'You can move a visit for free until 2 hours before it. Which visit is this about?',
  'payment': 'Please send a photo of the payment message. Never send a PIN or an OTP. Which payment is this about?',
  'order': 'Which order is this about, and what is wrong with it? A photo helps.',
  'record_access': 'You can end any access under You, Privacy. Which entry do you not recognise?',
  'consent_request': 'Nothing is shared until you agree, and you can say no. Who does the request name?',
  'other': 'Please write in a few words what happened.',
};

/// Twenty at a time. The cursor is the last message of the page before.
Object? _messages(MockCall c) {
  final all = c.server.list('listSupportMessages'), cursor = c.ask('cursor');
  final start = cursor == null ? 0 : all.indexWhere((m) => m['id'] == cursor) + 1;
  final page = all.skip(start).take(20).toList();
  return {'items': page, if (start + page.length < all.length) 'next': page.last['id']};
}

Object? _send(MockCall c) {
  final text = '${c.body['text'] ?? ''}'.trim(), topic = c.body['topic'], fileId = c.body['fileId'];
  if (text.isEmpty && topic == null && fileId == null) throw const No('message_empty', status: 422);
  if (text.length > longestText) throw const No('message_too_long', status: 422);
  final messages = c.server.list('listSupportMessages');
  final message = <String, dynamic>{
    'id': c.server.newId('sm'),
    'sender': 'me',
    'sentAt': stamp(c.now),
    if (text.isNotEmpty) 'text': text,
    'topic': ?topic,
    'aboutId': ?c.body['aboutId'],
    if (fileId != null) 'file': takeFile(c, fileId),
  };
  messages.insert(0, message);
  if (_replies[topic] case final reply?) {
    const wait = Duration(seconds: 1);
    final at = stamp(c.now.add(wait)), id = c.server.newId('sm');
    c.server.later(wait, () => messages.insert(0, {'id': id, 'sender': 'automatic', 'sentAt': at, 'text': reply}));
  }
  return message;
}

Object? _askForCall(MockCall c) {
  final phone = '${c.server.live<Json>('getPerson')['phone'] ?? ''}';
  if (phone.length < 4) throw const No('phone_missing');
  final open = c.server.keep('supportCalls', () => <Json>[]);
  if (open.isNotEmpty) throw const No('call_already_asked');
  final call = {
    'id': c.server.newId('call'),
    'askedAt': stamp(c.now),
    'phoneEnding': phone.substring(phone.length - 4),
  };
  open.add(call);
  // By then the team has called, and the person can ask again.
  c.server.later(const Duration(minutes: 30), open.clear);
  return call;
}
