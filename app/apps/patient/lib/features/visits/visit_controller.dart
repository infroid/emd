import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Can the call of a video visit be joined?
enum Gate { early, open, late }

/// By the visit. The server has the last word when the call is joined.
final gateProvider = Provider.autoDispose.family<Gate, Visit>((ref, visit) {
  final now = ref.watch(nowProvider), from = visit.joinFrom, until = visit.joinUntil;
  if (from == null || until == null) return Gate.late;
  // whoever tests the app can say that it is time
  if (usesMock && ref.watch(mockServerProvider).switches.anyTime) return Gate.open;
  if (now.isBefore(from)) return Gate.early;
  if (now.isBefore(until)) return Gate.open;
  // who was in the call can come back as long as the visit lasts
  final call = ref.watch(callProvider(visit.id)).value;
  return call == null || call.state == CallState.ended ? Gate.late : Gate.open;
});

extension VisitFacts on Visit {
  bool get coming => status == VisitStatus.booked;

  /// The last moment of a visit with a time.
  DateTime? get endsAt => startsAt?.add(Duration(minutes: minutes ?? 0));

  /// Its time has passed, and the page still has the answer from before.
  bool oldAt(DateTime now) => coming && (endsAt?.isBefore(now) ?? false);

  /// Moving and cancelling cost nothing any more only until then. Nobody knows here whether a doctor has answered a chat.
  bool lateToChange(DateTime now) => !(refundRule?.freeUntil?.isAfter(now) ?? true);
}
