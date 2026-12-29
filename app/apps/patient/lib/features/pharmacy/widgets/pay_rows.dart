import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/pay_ways.dart';
import '../checkout_controller.dart';
import 'items_sheet.dart';
import 'no_offer.dart';
import 'order_words.dart';

/// Where, when, what and how it is paid. A row without its question can not be changed any more.
class PayRows extends StatelessWidget {
  const PayRows(
    this.basket, {
    super.key,
    this.onAddress,
    this.onSlot,
    this.onWay,
    this.way = true,
    required this.onEdit,
  });
  final Basket basket;
  final VoidCallback? onAddress, onSlot, onWay;

  /// Off while the ways to pay stand above, side by side.
  final bool way;

  /// Null once the order was sent.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final w = context.words, chosen = basket.way, slot = basket.slot;
    return EmdSlab(
      children: [
        if (basket.pickup)
          EmdRow(w.pharmacyCollectCode, obj: Obj.shop, sub: basket.offer.pharmacy.branch)
        else ...[
          _address(context),
          if (slot != null) EmdRow(context.slotOf(slot), obj: Obj.clock, onPressed: onSlot),
        ],
        EmdRow(
          w.pharmacyMedicines(basket.quote.lines.length),
          obj: Obj.bag,
          say: '${w.pharmacyMedicines(basket.quote.lines.length)}: ${_names()}',
          onPressed: () => _items(context),
        ),
        if (way)
          EmdRow(
            context.payWay(chosen),
            obj: chosen.obj,
            say: onWay == null ? null : w.pharmacySayPayWay('${context.payWay(chosen)}, ${context.payWayHow(chosen)}'),
            onPressed: onWay,
          ),
      ],
    );
  }

  Widget _address(BuildContext context) {
    final w = context.words, address = basket.address;
    if (address == null) {
      return EmdRow(
        w.pharmacyNoAddress,
        obj: Obj.home,
        sub: w.pharmacyNoAddressWhy,
        subTone: Tone.warn,
        onPressed: () => context.open('account'),
      );
    }
    return EmdRow(context.placeOf(address), obj: address.obj, sub: address.text, onPressed: onAddress);
  }

  String _names() => basket.quote.lines.map((l) => l.product.name).join(', ');

  void _items(BuildContext context) {
    final prices = {for (final l in basket.offer.lines) l.productId: l.pricePaise}, w = context.words;
    context.sheet<void>(
      (sheet) => ItemsSheet(
        [
          for (final l in basket.quote.lines)
            if (prices[l.product.id] case final paise?) (l.product, paise),
        ],
        title: w.pharmacyMedicines(basket.quote.lines.length),
        foot: [
          if (onEdit == null)
            EmdButton(w.pharmacyDone, onPressed: () => sheet.closeSheet<void>())
          else
            EmdButtons([
              EmdButton.secondary(
                w.pharmacyChange,
                onPressed: () {
                  sheet.closeSheet<void>();
                  onEdit!();
                },
              ),
              EmdButton(w.pharmacyDone, onPressed: () => sheet.closeSheet<void>()),
            ]),
        ],
      ),
    );
  }
}

/// Back to the cart, with these medicines when it is not open any more.
void changeItems(BuildContext context, String ids) => backToStep(context, 'refillCart', {'add': ids});
