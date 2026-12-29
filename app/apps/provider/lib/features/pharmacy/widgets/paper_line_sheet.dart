import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../counter_controller.dart';
import '../stock_controller.dart';

/// One medicine from a prescription on paper: which one from the shelf, how it is taken, how many.
class PaperLineSheet extends ConsumerStatefulWidget {
  const PaperLineSheet({super.key});

  @override
  ConsumerState<PaperLineSheet> createState() => _PaperLineSheetState();
}

class _PaperLineSheetState extends ConsumerState<PaperLineSheet> {
  String _typed = '', _times = '';
  StockItem? _item;
  int? _need;

  @override
  Widget build(BuildContext context) {
    final w = context.words, typed = _typed.trim().toLowerCase(), item = _item;
    final found = [
      for (final s in ref.watch(stockProvider).value ?? const <StockItem>[])
        if (typed.length > 1 && s.name.toLowerCase().contains(typed)) s,
    ];
    final ready = item != null && _times.trim().isNotEmpty && (_need ?? 0) > 0 && _need! <= item.have;
    return EmdSheet(
      title: w.pharmacyAddMedicine,
      foot: [
        EmdButton(
          w.save,
          onPressed: !ready
              ? null
              : () => context.closeSheet(
                  RxLine(item.name, _times.trim(), _need!, (item.price * _need!).round(), h1: item.h1),
                ),
        ),
      ],
      children: [
        if (item == null) ...[
          EmdSearch(w.pharmacyPaperHint, autofocus: true, onChanged: (t) => setState(() => _typed = t)),
          const Gap(),
          if (typed.length > 1 && found.isEmpty)
            EmdEmpty(w.pharmacyNotHere, obj: Obj.box)
          else
            EmdSlab(
              children: [
                for (final s in found.take(5))
                  EmdRow(s.name, obj: s.obj, sub: w.pharmacyHave(s.have), onPressed: () => setState(() => _item = s)),
              ],
            ),
        ] else ...[
          EmdRow(
            item.name,
            obj: item.obj,
            sub: item.h1 ? w.pharmacyRegisterH1 : w.pharmacyHave(item.have),
            subTone: item.h1 ? Tone.warn : Tone.muted,
            value: w.change,
            onPressed: () => setState(() => _item = null),
          ),
          const Gap(),
          EmdField(
            w.pharmacyTimes,
            hint: '1-0-1',
            help: w.pharmacyTimesWhat,
            onChanged: (t) => setState(() => _times = t),
          ),
          const Gap(),
          EmdField(
            w.pharmacyHowManyWord,
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            error: (_need ?? 0) > item.have ? w.pharmacyHave(item.have) : null,
            onChanged: (t) => setState(() => _need = int.tryParse(t)),
          ),
        ],
      ],
    );
  }
}
