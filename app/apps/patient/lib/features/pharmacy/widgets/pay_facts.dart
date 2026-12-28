import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../checkout_controller.dart';

/// The amount, who gets it, and what is in it.
class PayAmount extends StatelessWidget {
  const PayAmount(this.basket, {super.key});
  final Basket basket;

  /// "Less ₹14 insurance" when nothing stands before it.
  static String _start(String line) => line[0].toUpperCase() + line.substring(1);

  @override
  Widget build(BuildContext context) {
    final w = context.words, bill = basket.bill, money = context.say.money, off = bill.benefit?.amountPaise ?? 0;
    final parts = [
      if (!basket.pickup) bill.deliveryPaise > 0 ? w.pharmacyFee(money(bill.deliveryPaise)) : w.pharmacyFreeDelivery,
      if (off > 0) w.pharmacyInsuranceOff(money(off)),
    ];
    return Column(
      children: [
        EmdBig(money(bill.totalPaise), over: w.pharmacyToShop(basket.offer.pharmacy.name), center: true),
        if (parts.isNotEmpty) ...[const Gap(), Words.small(_start(parts.join(', ')), center: true)],
      ],
    );
  }
}

/// How the amount comes about.
class BillMore extends StatelessWidget {
  const BillMore(this.basket, {super.key});
  final Basket basket;

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        bill = basket.bill,
        money = context.say.money,
        saved = basket.offer.genericSavingPaise ?? 0;
    final off = bill.benefit;
    return EmdMore(
      w.pharmacyBill,
      children: [
        EmdFactLines(total: true, [
          FactLine(w.pharmacyBillMedicines, money(bill.medicinesPaise)),
          if (!basket.pickup)
            FactLine(w.pharmacyBillDelivery, bill.deliveryPaise > 0 ? money(bill.deliveryPaise) : w.pharmacyFree),
          if (off != null)
            FactLine(w.pharmacyBillBenefit(off.insurer, (off.share * 100).round()), '−${money(off.amountPaise)}'),
          FactLine(w.pharmacyBillTotal, money(bill.totalPaise)),
        ]),
        const Gap.s(),
        Words(w.pharmacyMrp),
        if (saved > 0) Words(w.pharmacyGenericsSave(money(saved))),
      ],
    );
  }
}

/// Who sells it and who answers for it. For a lawyer to confirm: what a licensed pharmacy has to show here.
class SellerMore extends StatelessWidget {
  const SellerMore(this.shop, {super.key});
  final Pharmacy shop;

  @override
  Widget build(BuildContext context) {
    final w = context.words, pharmacist = shop.pharmacist, licence = shop.licenceNumber;
    return EmdMore(
      w.pharmacySeller,
      children: [
        EmdFactLines([
          FactLine(w.pharmacySoldBy, '${shop.name}, ${shop.branch ?? w.pharmacyOnline}'),
          FactLine(w.pharmacyLicence, licence ?? w.pharmacyLicenceMissing, licence == null ? Tone.warn : Tone.plain),
          FactLine(
            w.pharmacyPharmacist,
            pharmacist == null ? w.pharmacyPharmacistMissing : '${pharmacist.name}, ${pharmacist.registrationNumber}',
            pharmacist == null ? Tone.warn : Tone.plain,
          ),
        ]),
        const Gap.s(),
        Words(w.pharmacySellerNote),
      ],
    );
  }
}
