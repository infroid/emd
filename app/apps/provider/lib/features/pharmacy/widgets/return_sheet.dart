import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/money_book.dart';
import '../../../shared/rupees.dart';

/// Which sale comes back? Two things are checked first. It closes with the sale.
class ReturnSheet extends StatefulWidget {
  const ReturnSheet(this.sales, {super.key});

  /// Of the last seven days, the newest first.
  final List<Taking> sales;

  @override
  State<ReturnSheet> createState() => _ReturnSheetState();
}

class _ReturnSheetState extends State<ReturnSheet> {
  String _typed = '';
  bool _sealed = false;

  @override
  Widget build(BuildContext context) {
    final w = context.words, typed = _typed.trim().toLowerCase();
    final found = [
      for (final t in widget.sales)
        if (typed.length > 1 && (t.who.toLowerCase().contains(typed) || t.no.toLowerCase() == typed)) t,
    ];
    return EmdSheet(
      title: w.pharmacyReturn,
      children: [
        EmdCheck(
          w.pharmacySealed,
          note: w.pharmacySealedWhat,
          on: _sealed,
          onChanged: (on) => setState(() => _sealed = on),
        ),
        const Gap(),
        EmdSearch(w.pharmacyReturnHint, onChanged: (t) => setState(() => _typed = t)),
        const Gap(),
        if (typed.length > 1 && found.isEmpty)
          EmdEmpty(w.pharmacyNoSale, obj: Obj.receipt)
        else
          EmdSlab(
            children: [
              for (final t in found.take(5))
                EmdRow(
                  t.who,
                  lead: EmdAvatar(t.no),
                  sub: context.say.dayTime(t.at),
                  value: context.say.rupees(t.rupees),
                  onPressed: _sealed ? () => context.closeSheet(t) : null,
                ),
            ],
          ),
      ],
    );
  }
}
