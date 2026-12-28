import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'finding.dart';
import 'visits.dart';

/// Writing to a doctor.
final Map<String, Handler> messageHandlers = {
  'listDoctorMessages': (c) {
    final chat = _chat(c, doctorOf(c, c.path['doctorId']));
    return {...chat, ...pageOf(c, _messages(chat))};
  },
  'sendDoctorMessage': _send,
  'uploadMessageFile': _upload,
};

const _mb = 1000 * 1000;
const _largest = {'image/jpeg': 10 * _mb, 'image/png': 10 * _mb, 'application/pdf': 25 * _mb};

/// The chat with this doctor. Only the one with Dr. Rao has messages at first.
Json _chat(MockCall c, Json doctor) {
  final started = c.server.live<Json>('listDoctorMessages');
  if (doctor['id'] == 'rao') return started;
  return c.server.keep(
    'chat ${doctor['id']}',
    () => {'items': <Json>[], 'hours': doctor['chatHours'] ?? started['hours']},
  );
}

List<Json> _messages(Json chat) => (chat['items'] as List).cast<Json>();

List<Json> _files(MockCall c) => c.server.keep('messageFiles', () => []);

/// The visits by chat that have got their answer.
Set<Object?> _answered(MockCall c) => c.server.keep('answeredChats', () => {});
bool hasAnswered(MockCall c, Json visit) => _answered(c).contains(visit['id']);

Object? _send(MockCall c) {
  final doctor = verified(c, c.path['doctorId']), chat = _chat(c, doctor), sent = c.now;
  final text = '${c.body['text'] ?? ''}'.trim(), fileId = c.body['fileId'] as String?;
  final record = c.body['recordId'] == null ? null : _record(c);
  if (text.isEmpty && fileId == null && record == null) throw const No('nothing_to_send', status: 422);
  final message = {
    'id': c.server.newId('m'),
    'from': 'person',
    'sentAt': stamp(sent),
    if (text.isNotEmpty) 'text': text,
    if (fileId != null) 'file': c.server.find(_files(c), fileId, 'file_not_found'),
    'record': ?record,
  };
  _messages(chat).insert(0, message);
  chat['replyBy'] = _replyBy(chat['hours'] as Json, sent);
  final read = sent.add(const Duration(seconds: 1)), replied = sent.add(const Duration(seconds: 3));
  c.server.later(const Duration(seconds: 1), () => message['readAt'] = stamp(read));
  if (text.isNotEmpty) {
    c.server.later(const Duration(seconds: 3), () => _reply(c, doctor, chat, to: message, at: replied));
  }
  return message;
}

/// The one record that goes with the message. A record without a date has the day it was added.
Json _record(MockCall c) {
  final record = c.server.find(c.server.list('listRecords'), c.body['recordId'] as String, 'record_not_found');
  final until = c.body['recordUntil'];
  if (until == null || isPast(c, until)) throw const No('record_end_missing', status: 422);
  return {
    'recordId': record['id'],
    'title': record['title'],
    'kind': record['kind'],
    'date': record['date'] ?? DateTime.parse(record['addedAt'] as String).indiaDay.iso,
    'until': stamp(DateTime.parse(until as String)),
  };
}

/// One answer to the last text, also when several came quickly.
void _reply(MockCall c, Json doctor, Json chat, {required Json to, required DateTime at}) {
  final messages = _messages(chat);
  if (messages.firstWhere((m) => m['text'] != null) != to) return;
  messages.insert(0, {
    'id': c.server.newId('m'),
    'from': 'doctor',
    'sentAt': stamp(at),
    'text': 'Yes, book a video follow-up next week and we will check progress.',
  });
  chat.remove('replyBy');
  for (final visit in visitsOf(c)) {
    if (visit['kind'] == 'chat' && (visit['doctor'] as Json)['id'] == doctor['id']) _answered(c).add(visit['id']);
  }
}

/// The hours that the doctor aims for. Days without chat do not count.
String _replyBy(Json hours, DateTime sent) {
  const week = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
  final days = hours['days'] as List;
  var at = sent;
  for (var left = hours['replyWithinHours'] as int; left > 0;) {
    at = at.add(const Duration(hours: 1));
    if (days.contains(week[at.india.weekday - 1])) left--;
  }
  return stamp(at);
}

/// The pretend server cannot look into a file. A PDF whose name ends in a number of pages, as in `scan 24 pages.pdf`,
/// has so many.
Object? _upload(MockCall c) {
  doctorOf(c, c.path['doctorId']);
  final file = c.body['file'] as Json, name = file['name'] as String, bytes = file['bytes'] as int;
  final largest = _largest[file['mime']];
  if (largest == null) throw const No('file_type_not_accepted', status: 422);
  if (bytes > largest) throw const No('file_too_big', status: 422);
  final pages = RegExp(r'(\d+) pages\.pdf$').firstMatch(name)?.group(1);
  if (int.parse(pages ?? '1') > 20) throw const No('too_many_pages', status: 422);
  final id = c.server.newId('file');
  final kept = {'id': id, 'name': name, 'mime': file['mime'], 'bytes': bytes, 'url': 'https://files.example.com/$id'};
  _files(c).add(kept);
  return kept;
}
