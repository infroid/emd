import 'dart:math' as math;

import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'visits.dart';

/// A clinic of the samples opens at 9 and sees somebody every 15 minutes. At noon its doctor is 25 minutes late.
const _opens = 9 * 60, _each = 15, _late = 25;

int _place(DateTime at) => math.max(1, (at.minuteOfDay - _opens) ~/ _each + 1);

/// The number that goes with a time.
String tokenAt(DateTime at) => 'A${_place(at)}';

/// Where the person stands now. The queue moves on with the clock.
Json queueOf(MockCall c, Json visit) {
  if (visit['kind'] != 'in_person' || visit['status'] == 'cancelled') throw const No('no_queue');
  final at = startOf(visit), opens = at.indiaDay.at(_opens), late = at.minuteOfDay >= 12 * 60 ? _late : 0;
  final turn = at.add(Duration(minutes: late)), away = turn.difference(c.now).inMinutes;
  final token = visit['token'] as String? ?? tokenAt(at), mine = int.parse(token.substring(1));
  final ahead = math.min(mine - 1, (away / _each).ceil());
  final state = switch (visit['status']) {
    'booked' when c.now.isBefore(opens) => 'not_open',
    'booked' when ahead > 0 => 'waiting',
    'booked' => 'inside',
    _ => 'over',
  };
  return {
    'state': state,
    'token': token,
    'opensAt': stamp(opens),
    if (state == 'waiting') ...{
      'ahead': ahead - 1,
      'insideToken': 'A${mine - ahead}',
      'aboutAt': stamp(turn),
      if (late > 0) 'lateMinutes': late,
    },
    if (state == 'inside') 'insideToken': token,
  };
}
