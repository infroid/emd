import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/calls.dart';
import '../../shared/patient_words.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import '../../shared/vitals.dart';
import 'care_controller.dart';

/// A dangerous value in the clinic: the doctor is told now, and the patient goes in next. Closed before that, the patient stays on top of
/// the queue. Which values, what to ask and after how long to measure again: for a clinician to confirm.
class NuHighScreen extends ConsumerStatefulWidget {
  const NuHighScreen({super.key, required this.id});

  /// The token.
  final String id;

  @override
  ConsumerState<NuHighScreen> createState() => _NuHighScreenState();
}

class _NuHighScreenState extends ConsumerState<NuHighScreen> with Busy {
  bool _pain = false;

  Future<void> _tell(Waiting p, String value) async {
    final w = context.words, from = seatOf(RoleScope.of(context)).person;
    await attempt(() async {
      await ref
          .read(callsProvider.notifier)
          .call(
            p.token,
            patient: p.name,
            what: _pain ? '$value, ${w.nurseWithPain.toLowerCase()}' : value,
            where: w.nurseToken(p.token),
            from: from,
          );
      await ref.read(waitingProvider.notifier).finish(p.token);
      final desk = await ref.read(deskProvider.future);
      if (desk.tokens.any((t) => t.id == p.token && t.here)) await ref.read(deskProvider.notifier).moveUp(p.token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, last = ref.watch(vitalsProvider).value?[widget.id];
    final p = ref.watch(waitingProvider).value?.where((p) => p.token == widget.id).firstOrNull;
    final said = ref.watch(callsProvider).value?.where((c) => c.id == widget.id).firstOrNull;
    final bad = last?.fresh.entries.where((e) => e.key.alarm(e.value, p?.age)).firstOrNull;
    if (p == null || last == null || bad == null) {
      return EmdPage(
        head: EmdHead(w.nurseVitals, leading: const BackKey()),
        children: [EmdEmpty(w.nurseNothingHigh, obj: Obj.tick)],
      );
    }
    // a value that was measured after the call is news for the doctor
    final call = ref.watch(untoldProvider).contains(p.token) ? null : said;
    final upper = last.fresh[Vital.upper], who = context.firstNameOf(p.name);
    final isPressure = upper != null && (bad.key == Vital.upper || bad.key == Vital.lower);
    final name = isPressure ? w.vitalPressure : context.vitalName(bad.key);
    final value = isPressure ? last.pressure! : context.say.number(bad.value, decimals: bad.key.decimals);
    final shown = context.vitalsSaid(last, (v, _) => v == bad.key).first.$1, doctor = shortName(p.doctor);
    final dial = isPressure ? Vital.upper : bad.key, limits = dangerOf(dial, p.age), grown = grownUp(p.age);
    return EmdPage(
      head: EmdHead('${p.name}, ${p.age}', sub: p.token, leading: const BackKey(close: true)),
      foot: EmdFoot(
        children: [
          if (call == null)
            EmdButton.danger(
              w.nurseTell(doctor),
              icon: EmdIcons.telephone,
              onPressed: busy ? null : () => _tell(p, shown),
            )
          else
            EmdButton(w.nurseMeasureAgain, onPressed: () => context.swap('nuVitals', {'id': p.token})),
        ],
      ),
      children: [
        Center(
          child: EmdDial.gauge(
            isPressure ? upper : bad.value,
            min: dial.least,
            max: isPressure ? 220 : dial.most,
            lo: grown ? dial.lo : limits.under,
            hi: grown ? dial.hi : limits.from,
            tone: RingPart.late,
            size: 230,
            label: shown,
            children: [
              DiscSmall(name, tone: Tone.bad),
              DiscNumber(value),
              if (bad.key.unit.isNotEmpty) DiscSmall(bad.key.unit),
            ],
          ),
        ),
        const Gap(),
        if (call == null) ..._before(context, who) else ..._told(context, p, call, last, shown, doctor, who),
      ],
    );
  }

  List<Widget> _before(BuildContext context, String who) {
    final w = context.words;
    return [
      Words.title(w.nurseTellNow, center: true),
      Words.small(w.nurseSitsDown(who), center: true),
      const Gap.slab(),
      EmdSlab(
        children: [
          EmdRow(
            w.nurseAskPain,
            icon: EmdIcons.questionCircle,
            end: EmdSwitch(label: w.nurseAskPain, on: _pain, onChanged: (on) => setState(() => _pain = on)),
          ),
        ],
      ),
    ];
  }

  List<Widget> _told(
    BuildContext context,
    Waiting p,
    DoctorCall call,
    Measured last,
    String shown,
    String doctor,
    String who,
  ) {
    final w = context.words, coming = call.comingAt;
    return [
      Words.title(coming == null ? w.nurseIsTold(doctor) : w.nurseIsComing(doctor), center: true),
      Words.small(w.nurseGoesNext(who, p.room), center: true),
      const Gap.slab(),
      EmdSlab.pad(
        children: [
          EmdTimeline([
            if (last.at != null) Stop(shown, sub: context.say.time(last.at!)),
            Stop(w.nurseDoctorTold, sub: context.say.time(call.at)),
            if (coming != null) Stop(w.nurseIsComing(doctor), sub: context.say.time(coming)),
            Stop(
              w.nurseMeasureAgain,
              sub: context.say.time(call.at.add(const Duration(minutes: 5))),
              state: StopState.now,
            ),
          ]),
        ],
      ),
    ];
  }
}
