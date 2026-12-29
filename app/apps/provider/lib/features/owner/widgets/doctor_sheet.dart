import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/money_book.dart';
import '../../../shared/rupees.dart';
import '../owner_controller.dart';

/// What stands behind the line of one doctor: seen, waiting, missed, and what their visits brought today.
class DoctorSheet extends ConsumerWidget {
  const DoctorSheet(this.doctor, this.firm, {super.key});
  final DoctorDay doctor;
  final Firm firm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, d = doctor, book = ref.watch(moneyProvider(firm)).value;
    final mine = book?.on(context.say.now.indiaDay).where((t) => t.no.startsWith(d.line)).rupees;
    return EmdSheet(
      title: d.name,
      children: [
        EmdFacts([('${d.seen}', w.ownerSeen), ('${d.waiting}', w.ownerWaiting), ('${d.missed}', w.ownerMissed)]),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(w.ownerWait, obj: Obj.clock, value: '${d.wait}', unit: w.ownerMin),
            if (d.lateBy > 0)
              EmdRow(w.ownerLate, obj: Obj.watch, value: '${d.lateBy}', unit: w.ownerMin, valueTone: Tone.warn),
            if (mine != null) EmdRow(w.ownerTaken, obj: Obj.cash, value: context.say.rupees(mine)),
          ],
        ),
      ],
    );
  }
}
