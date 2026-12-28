import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pharmacy_controller.dart';

/// What these medicines (ids with commas between) cost at each pharmacy. Asked again when the prices run out.
final quoteProvider = FutureProvider.autoDispose.family<RefillQuote, String>((ref, ids) async {
  final wanted = ids.split(',').where((id) => id.isNotEmpty).toSet(), clock = ref.watch(clockProvider);
  final lines = (await ref.watch(refillsProvider.future)).where((l) => wanted.contains(l.medicineId)).toList();
  if (lines.length < wanted.length) throw const Refused('product_gone');
  final quote = await ref.watch(pharmacyRepository).quote([
    for (final l in lines) QuoteItem(productId: l.product.id, medicineId: l.medicineId),
  ]);
  final left = quote.validUntil.difference(clock.now()), soonest = const Duration(minutes: 1);
  ref.again(left < soonest ? soonest : left);
  return quote;
});

/// What the payment page needs: the prices, and the doors to deliver to.
typedef Till = ({RefillQuote quote, List<DeliveryAddress> addresses});

final tillProvider = FutureProvider.autoDispose.family<Till, String>((ref, ids) async {
  final addresses = ref.watch(deliveryAddressesProvider.future);
  return (quote: await ref.watch(quoteProvider(ids).future), addresses: await addresses);
});

extension OfferFacts on PharmacyOffer {
  bool get inStock => lines.every((l) => l.inStock);
  bool can(Handover way) => way == Handover.pickup ? pickup != null : delivery?.slots.isNotEmpty ?? false;

  /// What the person pays, all in all.
  OrderBill bill(Handover way) => way == Handover.pickup ? pickup!.bill : delivery!.bill;
  List<PaymentMethod> ways(Handover way) => way == Handover.pickup ? pickup!.paymentMethods : delivery!.paymentMethods;
}

/// One order as it is on the payment page: these medicines, from this pharmacy, like this.
class Basket {
  const Basket({
    required this.ids,
    required this.quote,
    required this.offer,
    required this.handover,
    required this.way,
    this.slot,
    this.address,
  });

  /// The medicines, with commas between.
  final String ids;
  final RefillQuote quote;
  final PharmacyOffer offer;
  final Handover handover;
  final PaymentMethod way;
  final DeliverySlot? slot;
  final DeliveryAddress? address;

  bool get pickup => handover == Handover.pickup;
  OrderBill get bill => offer.bill(handover);
  List<PaymentMethod> get ways => offer.ways(handover);

  /// Something has to be chosen first.
  bool get ready => pickup || (slot != null && address != null);

  Basket paidBy(PaymentMethod way) =>
      Basket(ids: ids, quote: quote, offer: offer, handover: handover, way: way, slot: slot, address: address);

  PlaceOrderRequest order(List<OrderPrescription> papers) => PlaceOrderRequest(
    quoteId: quote.id,
    pharmacyId: offer.pharmacy.id,
    handover: handover,
    slotId: slot?.id,
    addressId: address?.id,
    paymentMethod: way,
    prescriptionIds: _wantsPapers && papers.isNotEmpty ? [for (final p in papers) p.id] : null,
  );

  bool get _wantsPapers => quote.lines.any((l) => l.prescription == PrescriptionNeed.missing);
}

/// Where the one order stands that is being placed.
sealed class Checkout {
  const Checkout([this.basket]);

  /// Null while the person still chooses. From the first press on the order is fixed.
  final Basket? basket;
}

/// Nothing is on its way. [refused] is why the server said no to the last try: then it was not placed.
class Choosing extends Checkout {
  const Choosing([this.refused]);
  final String? refused;
}

/// Asked, the answer is on its way. [again]: the order is there, only its payment is tried once more.
class Sending extends Checkout {
  const Sending(Basket super.basket, {this.again = false});
  final bool again;
}

/// Asked, and no answer came. Nobody knows whether there is an order now, so only the same question with the same [key] may follow.
class Unsure extends Checkout {
  const Unsure(Basket super.basket, this.request, this.key, this.why);
  final PlaceOrderRequest request;
  final String key;
  final Object why;
}

/// The person approves it in a UPI app or at a bank.
class Paying extends Checkout {
  const Paying(Basket super.basket, this.order);
  final Order order;
}

/// The server says that this order was not paid. It can be paid again: it stays one order and one charge.
class NotPaid extends Checkout {
  const NotPaid(Basket super.basket, this.order, [this.refused]);
  final Order order;
  final String? refused;
}

/// The pharmacy has it.
class Placed extends Checkout {
  const Placed(this.order);
  final Order order;
}

/// It lives on after the page is left while an answer is missing. Whoever comes back finds the open order, and cannot place it twice.
final checkoutProvider = NotifierProvider.autoDispose<CheckoutKeeper, Checkout>(CheckoutKeeper.new);

class CheckoutKeeper extends Notifier<Checkout> {
  void Function()? _letGo;
  PharmacyRepository get _server => ref.read(pharmacyRepository);

  @override
  Checkout build() => const Choosing();

  void _go(Checkout next) {
    if (!ref.mounted) return;
    state = next;
    if (next is Choosing || next is NotPaid) {
      _release();
    } else {
      _letGo ??= ref.keepAlive().close;
    }
  }

  /// A second press while the first one is on its way does nothing.
  Future<void> place(Basket basket) async {
    if (state is Choosing) await _place(basket, basket.order(ref.read(papersProvider)), newKey());
  }

  Future<void> askAgain() async {
    if (state case Unsure(:final basket, :final request, :final key)) await _place(basket!, request, key);
  }

  Future<void> _place(Basket basket, PlaceOrderRequest request, String key) async {
    // an earlier try may have arrived, so later ones that never left the phone do not make it certain
    final doubt = switch (state) {
      Unsure(:final why) when why is! Offline => why,
      _ => null,
    };
    _go(Sending(basket));
    try {
      _answered(basket, await _server.place(request, key: key));
    } on Refused catch (e) {
      _refuse(basket, e.code);
    } on Object catch (e) {
      _go(Unsure(basket, request, key, doubt ?? e));
      // it may be there all the same
      if (ref.mounted) ref.invalidate(ordersProvider);
      if (e is! Failure) rethrow;
    }
  }

  /// Pays the order that is there once more.
  Future<void> payAgain() async {
    final at = state;
    if (at is! NotPaid) return;
    final basket = at.basket!, order = at.order;
    _go(Sending(basket, again: true));
    try {
      _answered(basket, await _server.pay(order.id, basket.way, key: newKey()));
    } on Refused catch (e) {
      switch (e.code) {
        // it is being paid, or was: the order itself says which
        case 'payment_waiting' || 'already_paid':
          _go(Paying(basket, order));
        case 'order_expired' || 'order_not_found':
          _refuse(basket, 'order_expired');
        default:
          _go(NotPaid(basket, order, e.code));
      }
    } on Object catch (e) {
      // the order knows whether the question arrived
      _go(Paying(basket, order));
      if (e is! Failure) rethrow;
    }
  }

  void payBy(PaymentMethod way) {
    if (state case NotPaid(:final basket, :final order)) state = NotPaid(basket!.paidBy(way), order);
  }

  /// What the server says about the order while the page waits.
  void heard(Order order) {
    if (state case Paying(:final basket)) _judge(basket!, order);
  }

  /// The page of the order opens now. What is still on the screen stays as it is, so that a press on its way out orders nothing.
  void seen() => _release();

  void _release() {
    _letGo?.call();
    _letGo = null;
  }

  /// A new attempt has its own page to approve it.
  void _answered(Basket basket, Order order) {
    _judge(basket, order);
    if (ref.mounted && state is Paying) openPayPage(order);
  }

  void openPayPage(Order order) {
    final url = Uri.tryParse(order.payment.payUrl ?? '');
    if (url != null && url.hasScheme) unawaited(ref.read(phoneToolsProvider).openPage(url));
  }

  void _judge(Basket basket, Order order) {
    if (!ref.mounted) return;
    if (order.status == OrderStatus.awaitingPayment) {
      return _go(order.payment.state == PaymentState.waiting ? Paying(basket, order) : NotPaid(basket, order));
    }
    if (order.cancelReason == OrderCancelReason.notPaid) return _refuse(basket, 'order_expired');
    ref.invalidate(papersProvider);
    _go(Placed(order));
  }

  void _refuse(Basket basket, String code) {
    // whatever it was, the prices, times or stock on the page are old
    if (ref.mounted) ref.invalidate(quoteProvider(basket.ids));
    _go(Choosing(code));
  }
}
