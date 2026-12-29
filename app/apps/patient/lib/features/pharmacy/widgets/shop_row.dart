import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../checkout_controller.dart';
import 'order_words.dart';

/// The pharmacies that bring it, or where it can be collected, and which of them is the quickest, the nearest and the cheapest.
class Shops {
  Shops(RefillQuote quote, this.handover) : offers = quote.offers.where((o) => o.can(handover)).toList();
  final Handover handover;
  final List<PharmacyOffer> offers;

  Iterable<PharmacyOffer> get _open => offers.where((o) => o.inStock);
  PharmacyOffer? _least(num Function(PharmacyOffer) of) =>
      _open.isEmpty ? null : _open.reduce((a, b) => of(b) < of(a) ? b : a);

  bool get _brings => handover == Handover.delivery;
  late final quickest = _least(
    (o) => _brings ? o.delivery!.slots.first.to.millisecondsSinceEpoch : o.pharmacy.distanceMeters ?? double.infinity,
  );
  late final cheapest = _least((o) => o.bill(handover).totalPaise);

  /// The one that was chosen before, as long as it can do this. Else the first that can.
  PharmacyOffer? chosen(String? id) => _open.where((o) => o.pharmacy.id == id).firstOrNull ?? _open.firstOrNull;
}

/// One pharmacy: how soon or how far, and what the person pays there in the end.
class ShopRow extends StatelessWidget {
  const ShopRow(this.offer, {super.key, required this.shops, required this.picked, required this.onPressed});
  final PharmacyOffer offer;
  final Shops shops;
  final bool picked;
  final VoidCallback onPressed;

  bool get _brings => shops.handover == Handover.delivery;
  DeliverySlot get _slot => offer.delivery!.slots.first;

  @override
  Widget build(BuildContext context) {
    final w = context.words, shop = offer.pharmacy, price = context.say.money(offer.bill(shops.handover).totalPaise);
    final marks = [
      if (_brings && _slot.from != null) context.say.day(_slot.from!),
      if (!offer.inStock) w.pharmacySoldOut,
      if (offer == shops.quickest) _brings ? w.pharmacyFastest : w.pharmacyNearest,
    ];
    final lowest = offer == shops.cheapest ? w.pharmacyLowest : null;
    return EmdRow(
      shop.name.replaceFirst(RegExp(r' Pharmacy$'), ''),
      lead: _dial(context),
      sub: marks.isEmpty ? null : [marks.first, ...marks.skip(1).map(lowerFirst)].join(', '),
      subTone: offer.inStock ? Tone.muted : Tone.warn,
      value: price,
      valueSub: lowest,
      picked: offer.inStock ? picked : null,
      say: [shop.name, _said(context), ...marks, price, ?lowest].join(', '),
      onPressed: offer.inStock ? onPressed : null,
    );
  }

  String _said(BuildContext context) {
    final w = context.words, metres = offer.pharmacy.distanceMeters;
    if (_brings) return context.slotOf(_slot);
    final ready = w.pharmacyReadyAround(context.say.time(offer.pickup!.readyAt));
    return metres == null ? ready : '${context.kilometres(metres)} ${w.pharmacyAway}, $ready';
  }

  /// A full ring is far away: two and a half hours, or three kilometres.
  EmdMiniDial _dial(BuildContext context) {
    final metres = offer.pharmacy.distanceMeters;
    if (!_brings && metres != null) {
      final number = context.say.number(metres / 1000, decimals: 1);
      return EmdMiniDial(
        flat: true,
        size: 64,
        number: number,
        unit: context.words.pharmacyUnit('km'),
        fill: RingShare(metres / 3000),
      );
    }
    if (_brings && _slot.from == null) {
      final wait = _slot.to.difference(context.say.now), said = context.timeParts(wait), share = wait.inMinutes / 150;
      return EmdMiniDial(flat: true, size: 64, number: said.$1, unit: said.$2, fill: RingShare(share));
    }
    return EmdMiniDial(flat: true, size: 64, obj: _brings ? Obj.calendar : Obj.shop);
  }
}

/// About the chosen one: how far or how soon, how it is rated, and when it said that it has everything.
class ShopFacts extends StatelessWidget {
  const ShopFacts(this.offer, {super.key, required this.handover});
  final PharmacyOffer offer;
  final Handover handover;

  @override
  Widget build(BuildContext context) {
    final w = context.words, shop = offer.pharmacy, metres = shop.distanceMeters, now = context.say.now;
    final where = handover == Handover.pickup
        ? (context.shortSpan(offer.pickup!.readyAt.difference(now)), w.pharmacyReadyIn)
        : metres == null
        ? (w.pharmacyOnline, w.pharmacyDeliveryOnly)
        : (context.kilometres(metres), w.pharmacyAway);
    final checked = now.difference(offer.stockCheckedAt).inMinutes;
    final about = [?shop.branch, if (shop.openAllHours) w.pharmacyAlwaysOpen];
    return Column(
      children: [
        EmdFacts([
          where,
          (context.say.number(shop.rating, decimals: 1), w.pharmacyRated),
          (w.pharmacyInStock, w.pharmacyAgo(checked < 0 ? 0 : checked)),
        ]),
        if (about.isNotEmpty) ...[const Gap(), Words.small(about.join(', '), center: true)],
      ],
    );
  }
}
