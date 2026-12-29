import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicine_texts.dart';

/// Asks for a count of [medicine]. Null: the person closed it, and nothing changes.
Future<num?> askCount(
  BuildContext context,
  Medicine medicine, {
  required String title,
  required num start,
  required num max,
  Obj? obj,
}) => context.sheet<num>((_) => _CountSheet(medicine, title: title, start: start, max: max, obj: obj ?? medicine.obj));

/// A count to change, and how much of the pack that is.
class _CountSheet extends StatefulWidget {
  const _CountSheet(this.medicine, {required this.title, required this.start, required this.max, required this.obj});
  final Medicine medicine;
  final String title;
  final num start, max;
  final Obj obj;

  @override
  State<_CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends State<_CountSheet> {
  late num _count = widget.start;

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.medicine, unit = w.medicineUnit(countUnitOf(m).name, _count);
    return EmdSheet(
      title: widget.title,
      foot: [EmdButton(w.medicinesSave, onPressed: () => context.closeSheet(_count))],
      children: [
        EmdDial.share(
          shareLeft(m, _count),
          size: 180,
          label: context.counted(m, _count),
          children: [EmdObject(widget.obj, size: 56), DiscSmall(unit)],
        ),
        const Gap.slab(),
        Center(
          child: EmdStepper(
            value: _count,
            max: widget.max,
            words: context.say.number(_count, decimals: 2),
            less: '${w.medicinesLess}, $unit',
            more: '${w.medicinesMoreOf}, $unit',
            onChanged: (n) => setState(() => _count = n),
          ),
        ),
      ],
    );
  }
}
