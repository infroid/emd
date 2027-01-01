import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/owner_asks.dart';
import '../../../shared/rupees.dart';
import '../../../shared/store_orders.dart';

/// What the store wants to buy, by supplier. Closes with the answer.
class OrderSheet extends ConsumerWidget {
  const OrderSheet(this.ask, {super.key});
  final OwnerAsk ask;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, ids = ask.no.split(',');
    return EmdSheet(
      title: w.hospitalOrderOf(context.say.rupees(ask.sum ?? 0)),
      sub: ask.why,
      foot: [
        EmdButton(w.hospitalYes, onPressed: () => context.closeSheet(true)),
        EmdButton.quiet(w.hospitalNo, onPressed: () => context.closeSheet(false)),
      ],
      children: [
        EmdSlab(
          children: [
            for (final o in ref.watch(ordersProvider).value ?? const <StoreOrder>[])
              if (ids.contains(o.id))
                EmdRow(
                  o.from,
                  obj: Obj.box,
                  sub: [for (final l in o.lines) '${l.ordered} ${l.name}'].join(', '),
                  value: context.say.rupees(o.sum),
                ),
          ],
        ),
      ],
    );
  }
}
