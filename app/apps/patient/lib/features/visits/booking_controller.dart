import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The kind of visit in an address, by its name in [VisitKind].
VisitKind? kindOf(String? name) => VisitKind.values.asNameMap()[name];

/// What somebody wants to book. A chat has no time.
typedef Wish = ({String doctorId, VisitKind kind, DateTime? at, VisitTopic? topic, String? reason});

final holdsProvider = Provider(Holds.new);

/// One wish is held once, however often the person presses or comes back to it, so there is never a second order to pay.
class Holds {
  Holds(this._ref);
  final Ref _ref;
  final _keys = <Wish, String>{}, _orders = <Wish, String>{};

  /// The id of the order. A wish without an answer goes out again with the same key.
  Future<String> hold(Wish wish) async {
    final known = _orders[wish];
    if (known != null && await _stands(known)) return known;
    _orders.remove(wish);
    final key = _keys[wish] ??= newKey();
    try {
      final order = await _ref
          .read(visitsRepository)
          .hold(wish.doctorId, wish.kind, startsAt: wish.at, topic: wish.topic, reason: wish.reason, key: key);
      _keys.remove(wish);
      return _orders[wish] = order.id;
    } on Refused {
      _keys.remove(wish);
      // the times or the doctor on the page are old
      _ref
        ..invalidate(freeTimesProvider)
        ..invalidate(doctorProvider(wish.doctorId));
      rethrow;
    }
  }

  /// This order is booked or its time is gone, so the next wish starts anew.
  void forget(String orderId) => _orders.removeWhere((_, id) => id == orderId);

  Future<bool> _stands(String orderId) async {
    final order = visitOrderProvider(orderId), look = _ref.listen(order, (_, _) {});
    try {
      _ref.invalidate(order);
      final now = await _ref.read(order.future);
      return now.visitId != null ||
          now.payment?.state == PaymentState.waiting ||
          now.heldUntil.isAfter(_ref.read(clockProvider).now());
    } on Refused {
      return false;
    } finally {
      look.close();
    }
  }
}

final movesProvider = Provider(Moves.new);

/// Moves a visit. One new time has one key, so an answer that got lost never moves it twice.
class Moves {
  Moves(this._ref);
  final Ref _ref;
  final _keys = <(String, DateTime), String>{};

  Future<void> move(String visitId, DateTime at) async {
    final key = _keys[(visitId, at)] ??= newKey();
    try {
      await _ref.read(visitsRepository).move(visitId, at, key: key);
      _keys.remove((visitId, at));
    } on Object catch (e) {
      if (e is Refused) _keys.remove((visitId, at));
      // it may have moved all the same
      _ref
        ..invalidate(visitProvider(visitId))
        ..invalidate(freeTimesProvider);
      rethrow;
    }
  }
}

/// The day and the time that stand chosen on the booking page.
typedef Pick = ({FreeDay day, FreeTime? time});

/// What the person picked counts while it is free. Otherwise the first day and, with [suggest], its first time without a clash.
/// Null: nothing is free.
Pick? pickOf(List<FreeDay> week, {Day? day, DateTime? at, required bool suggest}) {
  final open = week.where((d) => d.times.isNotEmpty);
  final on = open.where((d) => d.date == day).firstOrNull ?? open.firstOrNull;
  if (on == null) return null;
  final own = on.times.where((t) => t.startsAt == at).firstOrNull;
  return (day: on, time: own ?? (suggest ? _firstOf(on) : null));
}

FreeTime _firstOf(FreeDay day) => day.times.firstWhere((t) => t.clash == null, orElse: () => day.times.first);

/// The same time on another day, when it is free there too.
DateTime? sameTimeOn(FreeDay day, DateTime? at) =>
    day.times.where((t) => t.clash == null && t.startsAt.minuteOfDay == at?.minuteOfDay).firstOrNull?.startsAt;
