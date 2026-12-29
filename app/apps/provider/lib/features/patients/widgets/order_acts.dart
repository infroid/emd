import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/orders.dart';
import '../../../shared/reason_sheet.dart';
import '../../../shared/role.dart';

/// What a doctor can do with an order that runs: hold it, stop it, change how much. A changed dose is a new order that is signed again, and
/// the old one stays in the list as stopped.
class OrderActsSheet extends ConsumerStatefulWidget {
  const OrderActsSheet(this.id, {super.key});
  final String id;

  @override
  ConsumerState<OrderActsSheet> createState() => _OrderActsSheetState();
}

class _OrderActsSheetState extends ConsumerState<OrderActsSheet> with Busy {
  String get _me => seatOf(RoleScope.of(context)).person;

  Future<void> _set(WardOrder o, OrderState state, {String why = ''}) async {
    final by = _me, now = ref.read(clockProvider).now();
    final ok = await attempt(
      () => ref.read(wardOrdersProvider.notifier).set(o.id, (o) => o.copyWith(state: state, why: why, by: by, at: now)),
    );
    if (ok && mounted) context.closeSheet<void>();
  }

  Future<void> _why(WardOrder o, OrderState state) async {
    final w = context.words, hold = state == OrderState.held;
    final why = await context.askReason(
      hold ? w.patientsWhyHold : w.patientsWhyStop,
      sub: o.what,
      offered: [
        for (final r in const ['pressure', 'better', 'reaction', 'theatre', 'instead']) w.patientsOrderWhy(r),
      ],
      action: hold ? w.patientsHold : w.patientsStop,
      danger: !hold,
    );
    if (why != null && mounted) await _set(o, state, why: why);
  }

  Future<void> _dose(WardOrder o) async {
    final w = context.words, by = _me, keep = ref.read(wardOrdersProvider.notifier);
    var text = o.dose;
    final dose = await context.sheet<String>(
      (_) => StatefulBuilder(
        builder: (context, set) => EmdSheet(
          title: w.patientsNewDose,
          sub: '${o.what}, ${context.orderHow(o)}',
          foot: [
            EmdButton(
              w.save,
              onPressed: text.trim().isEmpty || text.trim() == o.dose ? null : () => context.closeSheet(text.trim()),
            ),
          ],
          children: [EmdField(w.orderDose, start: o.dose, onChanged: (t) => set(() => text = t))],
        ),
      ),
    );
    if (dose == null || !mounted) return;
    final now = ref.read(clockProvider).now();
    final ok = await attempt(() async {
      await keep.set(o.id, (o) => o.copyWith(state: OrderState.stopped, why: w.patientsDoseNow(dose), by: by, at: now));
      await keep.add(
        WardOrder(
          '${o.id} ${now.microsecondsSinceEpoch}',
          o.bed,
          o.kind,
          o.what,
          dose: dose,
          way: o.way,
          perDay: o.perDay,
          whenNeeded: o.whenNeeded,
          how: o.how,
          days: o.days,
          by: by,
          at: now,
          state: OrderState.unsigned,
        ),
      );
    });
    if (ok && mounted) context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, o = ref.watch(wardOrdersProvider).value?.where((o) => o.id == widget.id).firstOrNull;
    if (o == null) return EmdSheet(title: w.patientsOrders);
    final off = o.state == OrderState.held || o.state == OrderState.stopped, no = busy;
    return EmdSheet(
      title: [o.what, if (o.dose.isNotEmpty) o.dose].join(' '),
      sub: context.orderHow(o),
      children: [
        Words(context.orderBy(o), tone: off ? Tone.warn : Tone.muted),
        if (!off && o.why.isNotEmpty) Words.small(w.orderInSpite(o.why), tone: Tone.warn),
        const Gap(),
        EmdSlab(
          children: [
            if (o.state == OrderState.held)
              EmdRow(
                w.patientsGoOn,
                icon: EmdIcons.play,
                acts: true,
                onPressed: no ? null : () => _set(o, OrderState.on),
              ),
            if (!off && o.isMedicine)
              EmdRow(w.patientsNewDose, icon: EmdIcons.pencil, acts: true, onPressed: no ? null : () => _dose(o)),
            if (!off)
              EmdRow(
                w.patientsHold,
                icon: EmdIcons.pause,
                acts: true,
                onPressed: no ? null : () => _why(o, OrderState.held),
              ),
            if (o.state != OrderState.stopped)
              EmdRow(
                w.patientsStop,
                icon: EmdIcons.stop,
                danger: true,
                acts: true,
                onPressed: no ? null : () => _why(o, OrderState.stopped),
              ),
          ],
        ),
      ],
    );
  }
}
