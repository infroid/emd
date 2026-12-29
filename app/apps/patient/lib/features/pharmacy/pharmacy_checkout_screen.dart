import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/pay_ways.dart';
import 'checkout_controller.dart';
import 'widgets/no_offer.dart';
import 'widgets/order_words.dart';
import 'widgets/pay_foot.dart';
import 'widgets/pay_page.dart';
import 'widgets/pay_rows.dart';
import 'widgets/pay_wait_page.dart';

/// Where, when and how is it paid? From the first press on the server decides what this page shows.
class PharmacyCheckoutScreen extends ConsumerStatefulWidget {
  const PharmacyCheckoutScreen({super.key, required this.items, required this.pharmacy, this.mode});

  /// The ids of the medicines.
  final List<String> items;
  final String pharmacy;

  /// `delivery` or `pickup`.
  final String? mode;

  @override
  ConsumerState<PharmacyCheckoutScreen> createState() => _PharmacyCheckoutScreenState();
}

class _PharmacyCheckoutScreenState extends ConsumerState<PharmacyCheckoutScreen> {
  late final _ids = widget.items.join(',');
  late final _handover = widget.mode == Handover.pickup.name ? Handover.pickup : Handover.delivery;
  String? _slot, _address;
  PaymentMethod? _way;

  CheckoutKeeper get _keeper => ref.read(checkoutProvider.notifier);

  @override
  void initState() {
    super.initState();
    // it may have been placed while this page was closed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _leaveIfPlaced(ref.read(checkoutProvider));
    });
  }

  void _leaveIfPlaced(Checkout now) {
    if (now is! Placed || !(ModalRoute.isCurrentOf(context) ?? true)) return;
    _keeper.seen();
    context.swap('orderDone', {'id': now.order.id});
  }

  /// What the person chose, or the first of each. Null when this pharmacy can not do it any more.
  Basket? _basket(Till till) {
    final offer = till.quote.offers.where((o) => o.pharmacy.id == widget.pharmacy).firstOrNull;
    if (offer == null || !offer.inStock || !offer.can(_handover)) return null;
    final slots = offer.delivery?.slots ?? const [],
        ways = offer.ways(_handover),
        brings = _handover == Handover.delivery;
    return Basket(
      ids: _ids,
      quote: till.quote,
      offer: offer,
      handover: _handover,
      way: ways.contains(_way) ? _way! : ways.first,
      slot: brings ? slots.where((s) => s.id == _slot).firstOrNull ?? slots.first : null,
      address: brings ? till.addresses.where((a) => a.id == _address).firstOrNull ?? till.addresses.firstOrNull : null,
    );
  }

  Future<void> _askAddress(Till till, Basket basket) async {
    final all = {for (final a in till.addresses) a.id: a};
    final id = await context.askOne(
      context.words.pharmacyDeliverTo,
      all.keys.toList(),
      say: (id) => context.placeOf(all[id]!),
      sub: (id) => all[id]!.text,
      obj: (id) => all[id]!.obj,
      chosen: basket.address?.id,
    );
    if (id != null && mounted) setState(() => _address = id);
  }

  Future<void> _askSlot(Basket basket) async {
    final all = {for (final s in basket.offer.delivery!.slots) s.id: s};
    final id = await context.askOne(
      context.words.pharmacyWhen,
      all.keys.toList(),
      say: (id) => context.slotOf(all[id]!),
      obj: (id) => all[id]!.obj,
      chosen: basket.slot?.id,
    );
    if (id != null && mounted) setState(() => _slot = id);
  }

  /// Before the order, or for the next try to pay the one that is there.
  Future<void> _askWay(Basket basket) async {
    final way = await context.askPayWay(basket.ways, chosen: basket.way);
    if (way != null && mounted) _payBy(way);
  }

  void _payBy(PaymentMethod way) {
    setState(() => _way = way);
    _keeper.payBy(way);
  }

  void _place(Basket basket) {
    if (basket.address == null && !basket.pickup) {
      return context.toast(context.words.pharmacyNoAddress, kind: ToastKind.failed);
    }
    _keeper.place(basket);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(checkoutProvider, (_, now) => _leaveIfPlaced(now));
    final now = ref.watch(checkoutProvider), till = ref.watch(tillProvider(_ids));
    if (now is Sending || now is Paying || now is Placed) return PayWaitPage(now);
    final fresh = till.hasValue ? _basket(till.requireValue) : null, basket = now.basket ?? fresh;
    return PayPage(
      foot: basket == null ? null : PayFoot(now, basket: basket, onPlace: () => _place(basket)),
      children: [
        if (now.basket != null)
          PayView(now, basket: basket!, onWay: _payBy, rows: _rows(now, basket, null))
        else
          AsyncView(
            till,
            onRetry: () => ref
              ..invalidate(refillsProvider)
              ..invalidate(quoteProvider(_ids))
              ..invalidate(deliveryAddressesProvider),
            refused: (code) => noOfferFor(context, code),
            builder: (_, till) => fresh == null
                ? _gone(context)
                : PayView(now, basket: fresh, onWay: _payBy, rows: _rows(now, fresh, till)),
          ),
      ],
    );
  }

  /// Once the order was sent it stays as it is. Only the way to pay can change, when the server says that it was not paid.
  Widget _rows(Checkout now, Basket basket, Till? till) => PayRows(
    basket,
    onAddress: till == null ? null : () => _askAddress(till, basket),
    onSlot: till == null ? null : () => _askSlot(basket),
    way: now is! NotPaid,
    onWay: now is Unsure ? null : () => _askWay(basket),
    onEdit: till == null ? null : () => changeItems(context, basket.ids),
  );

  Widget _gone(BuildContext context) {
    final w = context.words;
    return EmdEmpty(
      w.pharmacySoldOut,
      obj: Obj.shop,
      action: w.pharmacyChooseAnother,
      onAction: () => backToStep(context, 'pharmacyPick', {'items': _ids}),
    );
  }
}
