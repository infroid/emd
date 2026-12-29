import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../orders_controller.dart';

/// One thing that came: how many, and the batch and end date as they stand on the box. What was ordered shows only after the count.
class GoodsSheet extends StatefulWidget {
  const GoodsSheet(this.line, {super.key, this.now});
  final OrderLine line;
  final Goods? now;

  @override
  State<GoodsSheet> createState() => _GoodsSheetState();
}

class _GoodsSheetState extends State<GoodsSheet> {
  late String _count = '${widget.now?.count ?? ''}', _batch = widget.now?.batch ?? '';
  late Day? _ends = widget.now?.ends;
  late bool _never = widget.now != null && widget.now!.ends == null;

  Future<void> _pick() async {
    final today = context.say.now.indiaDay;
    final d = await context.askDay(
      context.words.storeEnds,
      start: _ends ?? today.add(365),
      first: today.add(1),
      last: today.add(3650),
    );
    if (d != null && mounted) setState(() => _ends = d);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, n = int.tryParse(_count), ordered = widget.line.ordered;
    final soon = !_never && _ends != null && _ends!.since(context.say.now.indiaDay) < 90;
    final ready = n != null && _batch.trim().isNotEmpty && (_never || _ends != null);
    return EmdSheet(
      title: widget.line.name,
      foot: [
        EmdButton(
          w.save,
          onPressed: !ready
              ? null
              : () => context.closeSheet<Goods>((count: n, batch: _batch.trim(), ends: _never ? null : _ends)),
        ),
      ],
      children: [
        EmdField(
          w.storeHowMany,
          start: _count,
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          help: n == null ? null : (n == ordered ? w.storeAsOrdered : w.storeWasOrdered(ordered)),
          onChanged: (t) => setState(() => _count = t),
        ),
        const Gap(),
        EmdField(
          w.storeBatch,
          start: _batch,
          hint: 'N44',
          capitals: TextCapitalization.characters,
          onChanged: (t) => setState(() => _batch = t),
        ),
        const Gap(),
        if (!_never) ...[
          EmdPicker(
            w.storeEnds,
            value: _ends == null ? null : context.say.date(_ends!, year: true),
            hint: w.storeOnTheBox,
            onPressed: _pick,
          ),
          if (soon) Words.small(w.storeEndsSoon, tone: Tone.warn),
          const Gap(),
        ],
        EmdCheck(w.storeNeverEnds, on: _never, onChanged: (on) => setState(() => _never = on)),
      ],
    );
  }
}
