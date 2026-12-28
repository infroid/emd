import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'day.dart';
import 'my_visits.dart';

/// What patients answer after their visit, refills, and who is on track.
final Map<String, Handler> followUpHandlers = {
  'getFollowUps': _followUps,
  'noteReplySeen': _see,
  'noteReplyCall': (c) => _see(c)..['calledAt'] = stamp(c.now),
  'noteCheckInCall': _checkInCall,
  'sendReplyMessage': _write,
  'offerVisit': _offerVisit,
  'setReplyDone': (c) {
    final reply = _reply(c);
    if (c.body['done'] != true) return reply..remove('doneAt');
    return reply..['doneAt'] ??= stamp(c.now);
  },
  'approveRefills': _approve,
  'readOnTrack': _readOnTrack,
};

Json _live(MockCall c) => c.server.live<Json>('getFollowUps');
List<Json> _replies(MockCall c) => jsons(_live(c)['replies']);
Json _reply(MockCall c) => c.server.find(_replies(c), c.path['replyId'], 'reply_not_found');

/// Which visit a reply belongs to, by the id of the reply.
Map<String, String> _visitOfReply(MockCall c) =>
    c.server.keep('clinicVisitOfReply', () => {'r-arjun': 'v-arjun', 'r-sunita': 'v-sunita'});

/// Possible red flags first, then who waits longest. What is done comes last, and goes after a week.
Object? _followUps(MockCall c) {
  final all = _live(c), weekAgo = c.now.subtract(const Duration(days: 7));
  List<Json> now(String list, String doneAt) => [
    for (final x in jsons(all[list]))
      if (x[doneAt] == null || DateTime.parse(x[doneAt] as String).isAfter(weekAgo)) x,
  ];
  String place(Json r) => '${r['doneAt'] == null ? 0 : 1}${r['flag'] == 'possible_red_flag' ? 0 : 1}${r['repliedAt']}';
  return {
    'replies': now('replies', 'doneAt')..sort((a, b) => place(a).compareTo(place(b))),
    'toCall': all['toCall'],
    'refillRequests': now('refillRequests', 'approvedAt'),
    'onTrack': now('onTrack', 'readAt'),
  };
}

Object? _checkInCall(MockCall c) {
  final waiting = jsons(_live(c)['toCall']).where((p) => p['visitId'] == c.path['visitId']).firstOrNull;
  return (waiting ?? (throw const No.notFound('visit_not_found')))..['calledAt'] = stamp(c.now);
}

/// Whoever does something about a reply has seen it.
Json _see(MockCall c) => _reply(c)..['seenAt'] ??= stamp(c.now);

Object? _write(MockCall c) {
  final reply = _reply(c);
  if (words(c.body['text']).isEmpty) throw const No('message_empty', status: 422);
  _refuseIfStopped(c, reply);
  _see(c);
  _say(c, reply, 'doctor', c.body['text'] as String);
  return reply;
}

void _refuseIfStopped(MockCall c, Json reply) {
  if (messagesStopped(c, _visitOfReply(c)[reply['id']])) throw const No('follow_up_off');
}

void _say(MockCall c, Json reply, String sender, String text) =>
    jsons(reply['messages']).add({'id': c.server.newId('m'), 'sender': sender, 'text': text, 'sentAt': stamp(c.now)});

/// The clinic of the samples closes at 6 PM.
const _closing = 18 * 60;

Object? _offerVisit(MockCall c) {
  final reply = _reply(c), before = reply['offeredVisit'] as Json?;
  if (before != null && before['answer'] != 'other_time') throw const No('already_offered');
  final free = DateTime.parse(dayOf(c)['nextFreeAt'] as String);
  if (free.indiaDay.iso != dayOf(c)['date'] || free.minuteOfDay >= _closing) throw const No('no_time_today');
  _refuseIfStopped(c, reply);
  _see(c);
  reply['offeredVisit'] = {'startsAt': takeTime(c), 'offeredAt': stamp(c.now), 'answer': 'waiting'};
  final first = '${reply['name']}'.split(' ').first, at = free.india, minute = '${at.minute}'.padLeft(2, '0');
  _say(c, reply, 'doctor', '$first, kya aap aaj ${(at.hour + 11) % 12 + 1}:$minute par aa sakte hain?');
  c.server.later(const Duration(minutes: 1), () => _accept(c, reply));
  return reply;
}

/// The patient says yes, and the visit joins the queue. The reply still waits for the doctor.
void _accept(MockCall c, Json reply) {
  final offer = reply['offeredVisit'] as Json, visit = visitsOf(c)[_visitOfReply(c)[reply['id']]]!;
  offer['answer'] = 'accepted';
  _say(c, reply, 'patient', 'Haan');
  queueUp(
    c,
    {
      'startsAt': offer['startsAt'],
      for (final fact in ['name', 'age', 'sex', 'reason']) fact: ?visit[fact],
      'bookedBy': 'app',
      'here': false,
    },
    onFile: {
      for (final fact in ['patientId', 'allergies', 'history']) fact: ?visit[fact],
    },
  );
}

Object? _approve(MockCall c) {
  final ids = (c.body['refillRequestIds'] as List).cast<String>(), all = jsons(_live(c)['refillRequests']);
  if (ids.isEmpty) throw const No('none_chosen', status: 422);
  final chosen = [for (final id in ids) c.server.find(all, id, 'refill_not_found')];
  return [for (final refill in chosen) refill..['approvedAt'] ??= stamp(c.now)];
}

Object? _readOnTrack(MockCall c) {
  final groups = jsons(_live(c)['onTrack']), until = DateTime.parse(c.body['until'] as String);
  final seen = groups.where((g) => g['readAt'] == null && !DateTime.parse(g['until'] as String).isAfter(until));
  if (seen.firstOrNull case final group?) return group..['readAt'] = stamp(c.now);
  return groups.firstWhere((g) => g['readAt'] != null, orElse: () => groups.first);
}

/// Words that sort a reply first. A sample, for a clinician to confirm in each language.
final _redWords = RegExp('breath|chest|faint|saans|seene|behosh|khoon', caseSensitive: false);

/// A check-in of the patient becomes an open reply.
void addReply(MockCall c, Json visit, Json mine, Json answer) {
  final id = c.server.newId('r'), note = words(answer['note']), of = _visitOfReply(c), replies = _replies(c);
  final before = replies.where((r) => of[r['id']] == visit['id']).firstOrNull;
  final red = answer['feeling'] == 'worse' || _redWords.hasMatch(note);
  of[id] = visit['id'] as String;
  final reply = {
    'id': id,
    'name': visit['name'] ?? '',
    'age': ?visit['age'],
    'phone': ?before?['phone'],
    'visitedOn': mine['visitedOn'],
    'repliedAt': answer['sentAt'],
    'flag': red ? 'possible_red_flag' : 'please_review',
    'feeling': answer['feeling'],
    // Nobody translates here, and nobody knows the language.
    if (note.isNotEmpty) 'words': {'original': note, 'originalLanguage': 'und'},
    'symptoms': [
      for (final symptom in answer['symptoms'] as List)
        {'symptom': symptom, 'isNew': !words(visit['reason']).toLowerCase().contains('$symptom')},
    ],
    'startedMedicines': [
      for (final m in jsons(mine['medicines']))
        if (m['comparedToLast'] == 'new') (m['medicine'] as Json)['name'],
    ],
    'messages': <Json>[],
  };
  if (note.isNotEmpty) _say(c, reply, 'patient', note);
  replies.add(reply);
}
