import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/chart.dart';
import '../../../shared/chart_view.dart';
import '../../../shared/order_form.dart';
import '../../../shared/orders.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/role.dart';
import '../../../shared/stays.dart';
import '../../../shared/vitals.dart';
import '../../../shared/ward.dart';
import 'order_acts.dart';

/// One patient in a bed, for the doctor: is something wrong, how did it go since yesterday, what is ordered.
class StayView extends ConsumerWidget {
  const StayView(this.bed, {super.key});
  final String bed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, s = ref.watch(roundProvider).requireValue.firstWhere((s) => s.bed == bed);
    final a = allergiesOf(ref.watch(wardProvider).value?.where((b) => b.no == bed).firstOrNull?.allergy);
    final orders = [...?ref.watch(wardOrdersProvider).value?.where((o) => o.bed == bed)];
    final note = ref.watch(wardNotesProvider).value?.where((n) => n.bed == bed).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Words.title('${s.why}, ${w.patientsDay(s.day)}'),
        if (a.names.isNotEmpty)
          EmdStateLine(context.allergyLine(a), icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
        const Gap(),
        EmdSlab.pad(
          children: [
            for (final (i, v) in _signs(ref, s).indexed) ...[if (i > 0) const Gap(), v],
          ],
        ),
        const Gap(),
        EmdKeys.big([
          for (final (part, obj) in const [
            (ChartPart.results, Obj.lab),
            (ChartPart.medicines, Obj.pillbottle),
            (ChartPart.notes, Obj.report),
          ])
            KeyItem(
              w.chartPart(part.name),
              obj: obj,
              onPressed: () => context.open('dxChart', {'id': bed, 'part': part.name}),
            ),
        ]),
        if (note != null) ...[
          const Gap(),
          EmdNote(note.text, title: '${shortName(note.by)}, ${context.say.dayTime(note.at)}'),
        ],
        EmdSection(
          w.patientsOrders,
          action: w.patientsAddOrder,
          onAction: () => context.sheet<void>((_) => OrderForm(bed)),
        ),
        if (orders.isEmpty)
          Words.small(w.patientsNoOrders)
        else
          EmdSlab(
            children: [
              for (final o in orders) OrderRow(o, onPressed: () => context.sheet<void>((_) => OrderActsSheet(o.id))),
            ],
          ),
      ],
    );
  }

  /// What the nurse has measured last, or what the ward chart held before.
  List<Widget> _signs(WidgetRef ref, Stay s) {
    final now = ref.watch(vitalsProvider).value?[s.bed];
    const names = {Vital.oxygen: 'Oxygen', Vital.pulse: 'Pulse', Vital.breaths: 'Breaths', Vital.heat: 'Temperature'};
    return [
      for (final MapEntry(key: v, value: name) in names.entries)
        if (now?.values[v] ?? s.signs.where((x) => x.$1 == name).firstOrNull?.$2 case final value?) VitalLine(v, value),
    ];
  }
}

/// What ends the visit at a bed: sign what is new, or note that the doctor was here.
class StayActs extends ConsumerStatefulWidget {
  const StayActs(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<StayActs> createState() => _StayActsState();
}

class _StayActsState extends ConsumerState<StayActs> with Busy {
  Future<void> _sign() async {
    final by = seatOf(RoleScope.of(context)).person;
    if (!await attempt(() => ref.read(wardOrdersProvider.notifier).sign(widget.bed, by)) || !mounted) return;
    context.toast(context.words.patientsOrdersSigned);
  }

  Future<void> _wasHere() async {
    final w = context.words;
    final noted = await context.sheet<bool>(
      (_) => WardNoteSheet(widget.bed, title: w.patientsRoundNote, without: w.patientsNothingNew),
    );
    if (noted != true || !mounted) return;
    if (await attempt(() => ref.read(roundProvider.notifier).seen(widget.bed)) && mounted) {
      context.toast(w.patientsNoted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, s = ref.watch(roundProvider).requireValue.firstWhere((s) => s.bed == widget.bed);
    final all = ref.watch(wardOrdersProvider).value ?? const <WardOrder>[];
    final unsigned = all.where((o) => o.bed == widget.bed && o.state == OrderState.unsigned).length;
    if (unsigned > 0) return EmdButton(w.patientsSignOrders(unsigned), onPressed: busy ? null : _sign);
    return EmdButtons([
      if (s.leaving) EmdButton(w.patientsHome, onPressed: () => context.open('dxDischarge', {'id': s.bed})),
      if (s.seen)
        EmdButton.secondary(w.patientsSeenDone, onPressed: null)
      else
        EmdButton.secondary(w.patientsWasHere, icon: EmdIcons.check2, onPressed: busy ? null : _wasHere),
    ]);
  }
}
