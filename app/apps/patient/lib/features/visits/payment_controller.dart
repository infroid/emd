import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'booking_controller.dart';

/// Where the last press stands. How the payment itself stands, only the order says: `visitOrderProvider`.
sealed class PayStep {
  const PayStep();
}

/// Nothing is on its way. [problem] is why the server said no, or `none_arrived`: it looked and there is no payment.
class Ready extends PayStep {
  const Ready([this.problem]);
  final String? problem;
}

/// Asked, the answer is on its way.
class Sending extends PayStep {
  const Sending(this.way);
  final PaymentMethod way;
}

/// The answer. It counts until the page has loaded the order again.
class Answered extends PayStep {
  const Answered(this.order);
  final VisitOrder order;
}

/// Asked, and no answer came. Nobody knows whether it was paid, so only the same question with the same [key] may follow.
class Unsure extends PayStep {
  const Unsure(this.way, this.key, this.why, {this.looking = false});
  final PaymentMethod way;
  final String key;
  final Object why;

  /// The order is being asked right now.
  final bool looking;
}

/// By the id of the order. It lives on after the page is left while an answer is missing or a bank is asked, so whoever comes back
/// cannot pay twice, and the lists show the visit once it is booked.
final payProvider = NotifierProvider.autoDispose.family<PayKeeper, PayStep, String>(PayKeeper.new);

class PayKeeper extends Notifier<PayStep> {
  PayKeeper(this._id);
  final String _id;
  void Function()? _letGo;
  VisitOrder? _order;

  VisitsRepository get _server => ref.read(visitsRepository);

  @override
  PayStep build() {
    ref.listen(visitOrderProvider(_id), (_, now) {
      if (now.isLoading || now.hasError || !now.hasValue) return;
      _order = now.requireValue;
      _go(state is Answered ? const Ready() : state);
    });
    return const Ready();
  }

  void _go(PayStep next) {
    if (!ref.mounted) return;
    state = next;
    final open = next is Sending || next is Unsure || next is Answered || (_order?.asksBank ?? false);
    if (open) {
      _letGo ??= ref.keepAlive().close;
    } else {
      _letGo?.call();
      _letGo = null;
    }
  }

  /// A second press while the first one is on its way does nothing. [agreed] is the consent to a visit that is not in person, null
  /// where none is needed.
  Future<void> pay(PaymentMethod way, {bool? agreed}) async {
    final last = state;
    if (last is Sending) return;
    final key = last is Unsure ? last.key : newKey();
    _go(Sending(way));
    try {
      final order = await _server.pay(_id, way, remoteConsent: agreed, key: key);
      _go(Answered(order));
      openPayPage(order);
    } on Refused catch (e) {
      await _refused(e.code);
    } on Object catch (e) {
      _go(Unsure(way, key, e));
      if (e is! Failure) rethrow;
    }
  }

  Future<void> _refused(String code) async {
    if (code == 'hold_expired') {
      ref
        ..read(holdsProvider).forget(_id)
        ..invalidate(freeTimesProvider);
    }
    try {
      await look();
    } on Failure {
      // the page shows by itself that the order could not be loaded
    }
    // it is being paid, or was: the order itself says which
    final paid = code == 'payment_waiting' || code == 'already_paid';
    _go(paid ? const Ready() : Ready(code));
  }

  /// How does the order stand now? This asks and never pays.
  Future<VisitOrder> look() async {
    ref.invalidate(visitOrderProvider(_id));
    final order = await ref.read(visitOrderProvider(_id).future);
    return _order = order;
  }

  /// After no answer came: was it paid?
  Future<void> lookAgain() async {
    final last = state;
    if (last is! Unsure || last.looking) return;
    _go(Unsure(last.way, last.key, last.why, looking: true));
    try {
      final order = await look();
      _go(order.payment == null ? const Ready('none_arrived') : const Ready());
    } on Object catch (e) {
      _go(Unsure(last.way, last.key, last.why));
      if (e is! Failure) rethrow;
    }
  }

  /// Stops a payment that waits. Throws when nobody knows whether it was stopped.
  Future<void> stop() async {
    try {
      _go(Answered(await _server.cancelPayment(_id)));
    } on Refused {
      // it was paid or stopped in the meantime
      await look();
    }
  }

  void openPayPage(VisitOrder order) {
    final url = Uri.tryParse(order.payment?.payUrl ?? '');
    if (url != null && url.hasScheme) unawaited(ref.read(phoneToolsProvider).openPage(url));
  }
}

extension OrderFacts on VisitOrder {
  bool get booked => visitId != null;

  /// A UPI app or a bank has to answer. What is paid at the clinic waits too, but is booked at once.
  bool get asksBank => !booked && payment?.state == PaymentState.waiting;

  bool get remote => kind != VisitKind.inPerson;

  /// The bank took it all the same. It goes back.
  int get chargedPaise => payment?.chargedPaise ?? 0;

  /// How long before the visit it is free to cancel.
  int? get freeHours {
    final until = refundRule.freeUntil, at = startsAt;
    return until == null || at == null ? null : at.difference(until).inHours;
  }
}
