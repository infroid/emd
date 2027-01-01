import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/calls.dart';
import '../../../shared/chart.dart';
import '../../../shared/chart_view.dart';
import '../../../shared/check_row.dart';
import '../../../shared/doses.dart';
import '../../../shared/order_form.dart';
import '../../../shared/orders.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/role.dart';
import '../../../shared/vitals.dart';
import '../../../shared/ward.dart';
import '../../../shared/ward_tasks.dart';

/// One bed for the nurse: is something wrong, the last vitals, what is left to do in this shift, what the doctors have ordered.
class BedView extends ConsumerWidget {
  const BedView(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(wardProvider).requireValue.firstWhere((b) => b.no == no);
    if (b.isExpected) return _Expected(b);
    final vitals = ref.watch(vitalsProvider).value?[no], a = allergiesOf(b.allergy);
    final tasks = ref.watch(tasksProvider).value?.where((t) => t.bed == no).toList() ?? const <WardTask>[];
    final due = ref.watch(roundProvider).value?.where((d) => d.bed == no && d.end == DoseEnd.open).length ?? 0;
    final orders = [...?ref.watch(wardOrdersProvider).value?.where((o) => o.bed == no && !_waits(o))];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(
          '${b.name}, ${b.age}',
          lead: EmdAvatar(b.no),
          sub: [?b.why, if (b.day != null) w.nurseDay(b.day!)].join(', '),
        ),
        if (a.status != AllergyStatus.noneKnown)
          EmdStateLine(context.allergyLine(a), icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
        const Gap(),
        EmdSlab(
          label: w.nurseVitals,
          onPressed: () => context.open('nuVitals', {'id': no}),
          children: [
            for (final v in const [Vital.oxygen, Vital.pulse, Vital.heat])
              if (vitals?.values[v] case final value?)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: VitalLine(v, value, time: _older(context, vitals!, v)),
                ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Words.small(
                vitals == null
                    ? w.nurseNeverMeasured
                    : vitals.at == null
                    ? w.nurseMeasuredBefore
                    : w.nurseMeasuredAt(context.ago(vitals.at!)),
              ),
            ),
          ],
        ),
        const Gap(),
        EmdKeys.big([
          KeyItem(
            due == 0 ? w.nurseGive : w.nurseDue(due),
            obj: Obj.pillbottle,
            news: due > 0,
            onPressed: () => context.open('nuGive', {'id': no}),
          ),
          KeyItem(w.nurseVitals, obj: Obj.heartmonitor, onPressed: () => context.open('nuVitals', {'id': no})),
          KeyItem(w.chart, obj: Obj.clipboard, onPressed: () => context.open('nuChart', {'id': no})),
        ]),
        const Gap(),
        EmdSlab(
          children: [
            CheckRow(ref.watch(assessmentsProvider).value?[no], onPressed: () => context.open('nuFirst', {'id': no})),
          ],
        ),
        if (tasks.isNotEmpty) ...[
          EmdSection(w.nurseToDo),
          EmdSlab(children: [for (final t in tasks) _Task(t)]),
        ],
        EmdSection(
          w.nurseOrders,
          action: w.nurseByPhone,
          onAction: () => context.sheet<void>((_) => OrderForm(no, byPhone: true)),
        ),
        if (orders.isEmpty) Words.small(w.nurseNoOrders) else EmdSlab(children: [for (final o in orders) OrderRow(o)]),
      ],
    );
  }

  /// When a value was measured that is older than the rest. Null: with the last ones.
  String? _older(BuildContext context, Measured m, Vital v) {
    final at = m.timeOf(v);
    return at == m.at ? null : (at == null ? context.words.nurseMeasuredBefore.toLowerCase() : context.say.time(at));
  }

  /// Not signed by the doctor yet, so it is not for the ward. What was said on the phone counts at once.
  bool _waits(WardOrder o) => o.state == OrderState.unsigned && !o.byPhone;
}

/// Somebody is on the way to this bed.
class _Expected extends StatelessWidget {
  const _Expected(this.bed);
  final WardBed bed;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdMoment(
          '${bed.name}, ${bed.age}',
          obj: Obj.bed,
          small: true,
          words: [?bed.why, if (bed.from != null) w.nurseFrom(bed.from!)].join('. '),
        ),
        const Gap(),
        EmdStateLine(context.allergyLine(allergiesOf(bed.allergy)), icon: EmdIcons.questionCircle, tone: Tone.warn),
      ],
    );
  }
}

class _Task extends ConsumerStatefulWidget {
  const _Task(this.task);
  final WardTask task;

  @override
  ConsumerState<_Task> createState() => _TaskState();
}

class _TaskState extends ConsumerState<_Task> with Busy {
  /// The task ends once something stands on the chart.
  Future<void> _fluids() async {
    int lines() => ref.read(fluidsProvider).value?.where((f) => f.bed == widget.task.bed).length ?? 0;
    final before = lines();
    await context.sheet<void>((_) => FluidSheet(widget.task.bed));
    if (!mounted || lines() == before) return;
    await attempt(() => ref.read(tasksProvider.notifier).set(widget.task.id, done: true));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.task;
    return EmdRow(
      t.what,
      sub: context.say.clock(t.at),
      subTone: t.late && !t.done ? Tone.warn : Tone.muted,
      picked: t.done,
      many: true,
      onPressed: busy
          ? null
          : t.fluids && !t.done
          ? _fluids
          : () => attempt(() => ref.read(tasksProvider.notifier).set(t.id, done: !t.done)),
    );
  }
}

/// Somebody is worse: the ward doctor first, then who is on duty above, until one of them answers.
class BedActs extends ConsumerWidget {
  const BedActs(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(wardProvider).requireValue.firstWhere((b) => b.no == no);
    if (b.isExpected) return EmdButton(w.nurseTakeIn, onPressed: () => context.open('nuFirst', {'id': no}));
    final bad = b.state == PlaceState.bad;
    void call() => context.sheet<void>((_) => CallDoctorSheet(no));
    return bad
        ? EmdButton.danger(w.nurseCallDoctor, icon: EmdIcons.telephone, onPressed: call)
        : EmdButton.secondary(w.nurseCallDoctor, icon: EmdIcons.telephone, onPressed: call);
  }
}

/// The ladder of people who are called one after the other. The times are samples. For a clinician to confirm.
class CallDoctorSheet extends ConsumerStatefulWidget {
  const CallDoctorSheet(this.no, {super.key});
  final String no;

  @override
  ConsumerState<CallDoctorSheet> createState() => _CallDoctorSheetState();
}

class _CallDoctorSheetState extends ConsumerState<CallDoctorSheet> with Busy {
  bool _asked = false;

  /// The call stands on the phone of the doctor as long as nobody has come.
  void _call(BuildContext context, WardBed? bed, Measured? last) {
    if (_asked || bed?.name == null) return;
    _asked = true;
    final off = last == null ? const <String>[] : context.offSaid(last, bed!.age);
    final what = off.isEmpty ? context.words.nurseNeedsYou : off.take(2).join(', ');
    final where = context.words.nurseBed(widget.no), from = seatOf(RoleScope.of(context)).person;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      attempt(
        () =>
            ref.read(callsProvider.notifier).call(widget.no, patient: bed!.name!, what: what, where: where, from: from),
      );
    });
  }

  Future<void> _came() async {
    if (await attempt(() => ref.read(callsProvider.notifier).came(widget.no)) && mounted) context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, call = ref.watch(callsProvider).value?.where((c) => c.id == widget.no).firstOrNull;
    final bed = ref.watch(wardProvider).value?.where((b) => b.no == widget.no).firstOrNull;
    if (ref.watch(callsProvider).hasValue) _call(context, bed, ref.watch(vitalsProvider).value?[widget.no]);
    final coming = call?.comingAt;
    return EmdSheet(
      title: coming == null ? w.nurseCalling : w.nurseIsComing('Dr. Meera Nair'),
      sub: [w.nurseBed(widget.no), ?bed?.name].join(', '),
      foot: [EmdButton(w.nurseDoctorCame, onPressed: busy ? null : _came)],
      children: [
        EmdSlab.pad(
          children: [
            EmdTimeline([
              Stop(
                'Dr. Meera Nair',
                sub: coming == null ? w.nurseRings : w.nurseSaidComing(context.say.time(coming)),
                state: coming == null ? StopState.now : StopState.done,
              ),
              if (coming == null) ...[
                Stop('Dr. Neha Sheikh', sub: w.nurseIn5, state: StopState.todo),
                Stop('Dr. Vivek Rao', sub: w.nurseIn10, state: StopState.todo),
              ],
            ]),
          ],
        ),
      ],
    );
  }
}
