import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/ward.dart';
import '../care_controller.dart';

/// One bed for the nurse: is something wrong, the last vitals, what is left to do in this shift.
class BedView extends ConsumerWidget {
  const BedView(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(wardProvider).requireValue.firstWhere((b) => b.no == no);
    final vitals = (ref.watch(vitalsProvider), ref.read(vitalsProvider.notifier).of(no)).$2;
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
              Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: VitalLine(v, vitals[v]!)),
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
    final shown = context.say.number(value, decimals: vital == Vital.heat ? 1 : 0);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            start: Words.small(context.words.nurseVital(vital.name)),
            end: Words('$shown ${vital.unit}'.trim(), strong: true, tone: tone),
          ),
          const Gap.s(),
          EmdRange(
            value,
            lo: vital.lo,
            hi: vital.hi,
            tone: tone,
            label: context.words.nurseRange(context.say.number(vital.lo), context.say.number(vital.hi, decimals: 1)),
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
class CallDoctorSheet extends StatelessWidget {
  const CallDoctorSheet(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.nurseCalling,
      sub: w.nurseBed(no),
      foot: [EmdButton(w.nurseDoctorCame, onPressed: () => context.closeSheet<void>())],
      children: [
        EmdSlab.pad(
          children: [
            EmdTimeline([
              Stop('Dr. Arjun Kulkarni', sub: w.nurseNoAnswer('12:51 PM')),
              Stop('Dr. Neha Patil', sub: w.nurseRings, state: StopState.now),
              Stop('Dr. Vivek Rao', sub: w.nurseIn5, state: StopState.todo),
            ]),
          ],
        ),
      ],
    );
  }
}
