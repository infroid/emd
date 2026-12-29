import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'checkout_controller.dart';
import 'widgets/no_offer.dart';
import 'widgets/shop_row.dart';

/// Who brings it, or where do I collect it? Every price is what the person pays in the end.
class PharmacyPickScreen extends ConsumerStatefulWidget {
  const PharmacyPickScreen({super.key, required this.items, this.pharmacy});

  /// The ids of the medicines.
  final List<String> items;

  /// The one that was chosen before.
  final String? pharmacy;

  @override
  ConsumerState<PharmacyPickScreen> createState() => _PharmacyPickScreenState();
}

class _PharmacyPickScreenState extends ConsumerState<PharmacyPickScreen> {
  late final _ids = widget.items.join(',');
  var _handover = Handover.delivery;
  late String? _pharmacy = widget.pharmacy;

  void _next(PharmacyOffer offer) =>
      context.open('pharmacyCheckout', {'items': _ids, 'pharmacy': offer.pharmacy.id, 'mode': _handover.name});

  @override
  Widget build(BuildContext context) {
    final w = context.words, quote = ref.watch(quoteProvider(_ids));
    final shops = quote.hasValue ? Shops(quote.requireValue, _handover) : null, chosen = shops?.chosen(_pharmacy);
    return EmdPage(
      head: EmdHead(w.pharmacyWhich, leading: const BackKey()),
      foot: chosen == null
          ? null
          : EmdFoot(
              children: [
                EmdButton(
                  w.pharmacyToPayment(context.say.money(chosen.bill(_handover).totalPaise)),
                  onPressed: () => _next(chosen),
                ),
              ],
            ),
      children: [
        EmdSteps(at: 2, of: 3, label: w.pharmacyStep(2)),
        EmdSeg(
          label: w.pharmacyHowGet,
          options: [(Handover.delivery, w.pharmacyBring), (Handover.pickup, w.pharmacyCollect)],
          chosen: _handover,
          onChanged: (way) => setState(() => _handover = way),
        ),
        const Gap.slab(),
        AsyncView(
          quote,
          rows: 4,
          onRetry: () => ref
            ..invalidate(refillsProvider)
            ..invalidate(quoteProvider(_ids)),
          refused: (code) => noOfferFor(context, code),
          builder: (_, _) => shops!.offers.isEmpty ? _none(context) : _list(context, shops, chosen),
        ),
      ],
    );
  }

  Widget _none(BuildContext context) {
    final w = context.words, brings = _handover == Handover.delivery;
    return EmdEmpty(
      brings ? w.pharmacyNoShop : w.pharmacyNoCollect,
      obj: Obj.shop,
      words: brings ? w.pharmacyNoShopWhy : null,
      action: w.pharmacyChangeList,
      onAction: () => backToStep(context, 'refillCart', const {}),
    );
  }

  Widget _list(BuildContext context, Shops shops, PharmacyOffer? chosen) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EmdSlab(
        label: context.words.pharmacyTitle,
        choice: true,
        children: [
          for (final offer in shops.offers)
            ShopRow(
              offer,
              shops: shops,
              picked: offer == chosen,
              onPressed: () => setState(() => _pharmacy = offer.pharmacy.id),
            ),
        ],
      ),
      const Gap.slab(),
      if (chosen == null) _none(context) else ShopFacts(chosen, handover: _handover),
    ],
  );
}
