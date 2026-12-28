import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../pharmacy_controller.dart';
import 'order_words.dart';

/// The dial is the medicine that runs out first, the small ones come after it, and under them the order on its way.
class ShelfView extends StatelessWidget {
  const ShelfView(this.shelf, {super.key});
  final Shelf shelf;

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = shelf.medicines, live = shelf.live;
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
        if (live != null) ...[
          const Gap.slab(),
          EmdSlab(
            children: [
              EmdRow(
                context.orderState(live),
                obj: live.obj,
                sub: context.orderWhen(live),
                onPressed: () => context.open('orderTrack', {'id': live.id}),
              ),
            ],
          ),
        ],
        const Gap.slab(),
      ],
    );
  }

  Widget _dial(BuildContext context, OnShelf m) => EmdDial.share(
    m.share ?? 0,
    size: 220,
    tone: m.tone,
    label: context.words.pharmacyRunsOutFirst(m.medicine.name, context.leftOf(m)),
    children: [
      EmdObject(m.medicine.obj, size: 64),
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
