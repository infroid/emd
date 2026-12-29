import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/calls.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/role.dart';
import '../../../shared/vitals.dart';
import '../../../shared/ward.dart';
import '../care_controller.dart';

/// One bed for the nurse: is something wrong, the last vitals, what is left to do in this shift.
class BedView extends ConsumerWidget {
  const BedView(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(wardProvider).requireValue.firstWhere((b) => b.no == no);
    final vitals = ref.watch(vitalsProvider).value?[no];
    final tasks = ref.watch(tasksProvider).value?.where((t) => t.bed == no).toList() ?? const <WardTask>[];
    final due = ref.watch(dosesProvider).value?.where((d) => d.bed == no && d.end == DoseEnd.open).length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(
          '${b.name}, ${b.age}',
          lead: EmdAvatar(b.no),
          sub: [?b.why, if (b.day != null) w.nurseDay(b.day!)].join(', '),
        ),
        if (b.allergy != null)
          EmdStateLine(w.allergyTo(b.allergy!), icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
        const Gap(),
        EmdSlab(
          label: w.nurseVitals,
          onPressed: () => context.open('nuVitals', {'id': no}),
          children: [
            for (final v in const [Vital.oxygen, Vital.pulse, Vital.heat])
              if (vitals?.values[v] case final value?)
                Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: VitalLine(v, value)),
            Words.small(
              vitals == null
                  ? w.nurseNeverMeasured
                  : vitals.at == null
                  ? w.nurseMeasuredBefore
                  : w.nurseMeasuredAt(context.ago(vitals.at!)),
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
          KeyItem(w.nurseUsed, obj: Obj.injection, onPressed: () => context.open('nuUse', {'id': no})),
        ]),
        if (tasks.isNotEmpty) ...[
          EmdSection(w.nurseToDo),
          EmdSlab(children: [for (final t in tasks) _Task(t)]),
        ],
      ],
    );
  }
}

/// A vital on the range of the ward.
class VitalLine extends StatelessWidget {
  const VitalLine(this.vital, this.value, {super.key});
  final Vital vital;
  final double value;

  @override
  Widget build(BuildContext context) {
    final tone = vital.off(value) ? Tone.bad : Tone.plain;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            start: Words.small(context.vitalName(vital)),
            end: Words(context.vitalShown(vital, value), strong: true, tone: tone),
          ),
          const Gap.s(),
          EmdRange(
            value,
            lo: vital.lo!,
            hi: vital.hi!,
            tone: tone,
            label: context.words.nurseRange(context.say.number(vital.lo!), context.say.number(vital.hi!, decimals: 1)),
          ),
        ],
      ),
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
  @override
  Widget build(BuildContext context) {
    final t = widget.task;
    return EmdRow(
      t.what,
      sub: context.say.clock(t.at),
      subTone: t.late && !t.done ? Tone.warn : Tone.muted,
      picked: t.done,
      many: true,
      onPressed: busy ? null : () => attempt(() => ref.read(tasksProvider.notifier).set(t.id, done: !t.done)),
    );
  }
}

/// Somebody is worse: the ward doctor first, then who is on duty above, until one of them answers.
class BedActs extends ConsumerWidget {
  const BedActs(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    final bad = ref.watch(wardProvider).requireValue.firstWhere((b) => b.no == no).state == PlaceState.bad;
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
    final off = [
      for (final e in last?.values.entries ?? const <MapEntry<Vital, double>>[])
        if (e.key.off(e.value)) '${context.vitalName(e.key)} ${context.vitalShown(e.key, e.value)}',
    ];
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

  @override
  Widget build(BuildContext context) {
    final w = context.words, call = ref.watch(callsProvider).value?.where((c) => c.id == widget.no).firstOrNull;
    final bed = ref.watch(wardProvider).value?.where((b) => b.no == widget.no).firstOrNull;
    if (ref.watch(callsProvider).hasValue) _call(context, bed, ref.watch(vitalsProvider).value?[widget.no]);
    final coming = call?.comingAt;
    return EmdSheet(
      title: coming == null ? w.nurseCalling : w.nurseIsComing('Dr. Meera Nair'),
      sub: [w.nurseBed(widget.no), ?bed?.name].join(', '),
      foot: [EmdButton(w.nurseDoctorCame, onPressed: () => context.closeSheet<void>())],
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
                Stop('Dr. Neha Patil', sub: w.nurseIn5, state: StopState.todo),
                Stop('Dr. Vivek Rao', sub: w.nurseIn10, state: StopState.todo),
              ],
            ]),
          ],
        ),
      ],
    );
  }
}
