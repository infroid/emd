import '../../mock_server.dart';
import 'visits.dart';

/// The call of a video visit.
final Map<String, Handler> callHandlers = {
  'joinCall': _join,
  'getCall': (c) => callsOf(c)[visitOf(c)['id']] ?? (throw const No('not_joined')),
  'setCallRecording': (c) {
    final call = callsOf(c)[visitOf(c)['id']], recording = call?['recording'] as Json?;
    if (call?['state'] != 'live') throw const No('not_live');
    if (recording!['consent'] != true) throw const No('no_recording_consent');
    recording['running'] = c.body['running'];
    return call;
  },
};

/// The calls that were joined, by visit.
Map<Object?, Json> callsOf(MockCall c) => c.server.keep('visitCalls', () => {});

void endCall(MockCall c, Object? visitId) {
  final call = callsOf(c)[visitId];
  call?['state'] = 'ended';
  (call?['recording'] as Json?)?['running'] = false;
}

Object? _join(MockCall c) {
  final visit = visitOf(c), id = visit['id'], before = callsOf(c)[id];
  if (visit['kind'] != 'video') throw const No('not_a_video_visit');
  if (visit['status'] != 'booked') throw const No('not_upcoming');
  if (!c.server.switches.anyTime) {
    if (!isPast(c, visit['joinFrom'])) throw const No('too_early');
    // Who was in the call can come back as long as the visit lasts.
    if (before == null && isPast(c, visit['joinUntil'])) throw const No('call_over');
  }
  final consent = c.body['recordingConsent'] == true;
  // Coming back means that the connection was lost, so nothing is recorded any more.
  final call = callsOf(c)[id] = {
    'visitId': id,
    'state': before?['state'] ?? 'waiting_room',
    'heldMinutes': 10,
    'captionLanguages': ['en', 'hi'],
    'recording': <String, dynamic>{
      'consent': consent,
      'running': false,
      // How long a recording is kept is a sample, the legal review has to set it.
      if (consent) ...{'recipient': visit['doctor'], 'keptUntil': stamp(c.now.add(const Duration(days: 30)))},
    },
  };
  c.server.later(const Duration(seconds: 2), () {
    if (call['state'] == 'waiting_room') call['state'] = 'live';
  });
  return {
    ...call,
    'serverUrl': 'wss://calls.example.com/visit-$id',
    'token': c.server.newId('sample-token'),
    'tokenExpiresAt': stamp(c.now.add(const Duration(minutes: 10))),
  };
}
