import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/orders.dart';
import '../../../shared/role.dart';
import '../../../shared/rx_check.dart';
import '../../../shared/vitals.dart';
import '../../../shared/ward.dart';
import '../../../shared/ward_dose.dart';

/// Everything that waits for a signature at a bed, read once more before it is signed: what it is, what it takes the place of, and what the app
/// did not check.
class SignOrdersSheet extends ConsumerStatefulWidget {
  const SignOrdersSheet(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<SignOrdersSheet> createState() => _SignOrdersSheetState();
}

class _SignOrdersSheetState extends ConsumerState<SignOrdersSheet> with Busy {
  Future<void> _sign() async {
    final w = context.words, by = seatOf(RoleScope.of(context)).person, at = ref.read(clockProvider).now();
    final ok = await attempt(
      () => ref
          .read(wardOrdersProvider.notifier)
          .sign(widget.bed, by, at, insteadWhy: (now) => w.patientsDoseNow(now.dose)),
    );
    if (!ok || !mounted) return;
    context
      ..toast(w.patientsOrdersSigned)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = ref.watch(wardOrdersProvider).value ?? const <WardOrder>[];
    final b = ref.watch(wardProvider).value?.where((b) => b.no == widget.bed).firstOrNull;
    final kg = ref.watch(vitalsProvider).value?[widget.bed]?.values[Vital.weight];
    final waiting = [
      for (final o in all)
        if (o.bed == widget.bed && o.state == OrderState.unsigned) o,
    ];
    final checks = {
      for (final o in waiting)
        if (o.isMedicine) o: checkOrder(o, all, b, kg),
    };
    final not = context.notChecked(
      names: [
        for (final c in checks.values)
          if (!c.known) c.name,
      ],
      doses: [
        for (final MapEntry(key: o, value: c) in checks.entries)
          if (c.known && (c.dose == null || (o.whenNeeded.isNotEmpty && !c.tooMuch))) c.name,
      ],
      clashes: checks.isNotEmpty,
    );
    return EmdSheet(
      title: w.patientsSignOrders(waiting.length),
      sub: [if (b?.name != null) '${b!.name}, ${b.age}', w.patientsBed(widget.bed)].join(', '),
      foot: [
        EmdButton(w.patientsSignAll, icon: EmdIcons.pen, onPressed: busy || waiting.isEmpty ? null : _sign),
        EmdButton.quiet(w.notYet, onPressed: busy ? null : () => context.closeSheet<void>()),
      ],
      children: [
        EmdSlab(
          children: [
            for (final o in waiting)
              EmdRow(
                [o.what, if (o.dose.isNotEmpty) o.dose].join(' '),
                obj: o.kind.obj,
                sub: context.orderHow(o),
                under: [
                  if (all.where((old) => old.id == o.replaces).firstOrNull case final old?)
                    Words.small(w.patientsInstead(old.dose), tone: Tone.warn),
                  if (checks[o] case final c?) ...context.checkMarks(c),
                  if (o.why.isNotEmpty) Words.small(w.orderInSpite(o.why), tone: Tone.warn),
                  if (o.byPhone) Words.small(w.orderByPhone, tone: Tone.muted),
                ],
              ),
          ],
        ),
        if (not != null) ...[
          const Gap.s(),
          EmdFactLines([FactLine(w.checkNot, not, Tone.warn)]),
        ],
      ],
    );
  }
}
