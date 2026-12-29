import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../pharmacy_controller.dart';
import 'order_words.dart';

/// The dial is the medicine that runs out first, the small ones come after it.
class ShelfView extends StatelessWidget {
  const ShelfView(this.shelf, {super.key});
  final Shelf shelf;

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = shelf.medicines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (all.isEmpty)
          EmdEmpty(
            w.pharmacyNoMedicines,
            obj: Obj.pillbottle,
            action: w.pharmacyAddMedicine,
            onAction: () => context.open('rxNew'),
          )
        else
          _dial(context, all.first),
        if (all.length > 1) ...[
          EmdSection(w.pharmacyNext, action: w.pharmacyAll, say: w.pharmacySayAll, onAction: () => context.open('rx')),
          EmdRings([for (final m in all.skip(1).take(3)) _ring(context, m)]),
        ],
      ],
    );
  }

  Widget _dial(BuildContext context, OnShelf m) => EmdDial.share(
    m.share ?? 0,
    size: 200,
    tone: m.tone,
    label: context.words.pharmacyRunsOutFirst(m.medicine.name, context.leftOf(m)),
    children: [
      EmdObject(m.medicine.obj, size: 52),
      DiscTitle(m.medicine.name),
      DiscSmall(
        context.leftOf(m),
        tone: switch (m.tone) {
          RingPart.late => Tone.bad,
          RingPart.watch => Tone.warn,
          _ => Tone.muted,
        },
      ),
    ],
  );

  RingItem _ring(BuildContext context, OnShelf m) {
    final left = context.lastsFor(m), share = m.share;
    return RingItem(
      m.medicine.name,
      sub: left,
      obj: m.medicine.obj,
      fill: share == null ? null : RingShare(share),
      tone: m.tone,
      say: context.words.pharmacySayRefill(m.medicine.name, left),
      onPressed: () => context.open('refillCart', {'add': m.medicine.id}),
    );
  }
}

/// The order that is on its way.
class LiveOrder extends StatelessWidget {
  const LiveOrder(this.order, {super.key});
  final Order order;

  @override
  Widget build(BuildContext context) => EmdSlab(
    children: [
      EmdRow(
        context.orderState(order),
        obj: order.obj,
        sub: context.orderWhen(order),
        onPressed: () => context.open('orderTrack', {'id': order.id}),
      ),
    ],
  );
}
