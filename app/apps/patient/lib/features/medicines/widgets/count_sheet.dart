import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicine_texts.dart';

/// Asks for a count of [medicine], or with [days] for a number of days. Null: the person closed it, and nothing changes.
Future<num?> askCount(
  BuildContext context,
  Medicine medicine, {
  required String title,
  required num start,
  required num max,
  Obj? obj,
  bool days = false,
}) => context.sheet<num>(
  (_) => _CountSheet(medicine, title: title, start: start, max: max, obj: obj ?? medicine.obj, days: days),
);

/// Corrects how many are left at home.
Future<void> correctCount(BuildContext context, WidgetRef ref, Medicine m) async {
  final w = context.words,
      stock = ref.read(stockProvider.notifier),
      left = stock.of(m.id).left ?? 0,
      whole = wholeOf(m, left);
  final count = await askCount(context, m, title: w.medicinesHowManyLeft, start: left, max: whole < 999 ? 999 : whole);
  if (count == null || !context.mounted) return;
  stock.setLeft(m.id, count);
  context.toast(w.medicinesCountSet(context.counted(m, count)));
}

/// A count to change.
class _CountSheet extends StatefulWidget {
  const _CountSheet(
    this.medicine, {
    required this.title,
    required this.start,
    required this.max,
    required this.obj,
    required this.days,
  });
  final Medicine medicine;
  final String title;
  final num start, max;
  final Obj obj;
  final bool days;

  @override
  State<_CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends State<_CountSheet> {
  late num _count = widget.start;

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.medicine;
    final unit = widget.days ? w.medicinesDayWord(_count.round()) : w.medicineUnit(countUnitOf(m).name, _count);
    return EmdSheet(
      title: widget.title,
      foot: [EmdButton(w.medicinesSave, onPressed: () => context.closeSheet(_count))],
      children: [
        EmdDial.plain(
          size: 148,
          label: '${context.say.number(_count, decimals: 2)} $unit',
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
