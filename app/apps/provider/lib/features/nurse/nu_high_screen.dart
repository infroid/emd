import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/calls.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';
import '../../shared/vitals.dart';
import 'care_controller.dart';

/// A dangerous value in the clinic: the doctor is told now, and the patient goes in next. Which values, what to ask and after how long to
/// measure again: for a clinician to confirm.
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
    final w = context.words;
    await attempt(
      () => ref
          .read(callsProvider.notifier)
          .call(
            p.token,
            patient: p.name,
            what: _pain ? '$value, ${w.nurseWithPain.toLowerCase()}' : value,
            where: w.nurseToken(p.token),
            from: seatOf(RoleScope.of(context)).person,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, last = ref.watch(vitalsProvider).value?[widget.id];
    final p = ref.watch(waitingProvider).value?.where((p) => p.token == widget.id).firstOrNull;
    final call = ref.watch(callsProvider).value?.where((c) => c.id == widget.id).firstOrNull;
    final bad = last?.values.entries.where((e) => e.key.alarm(e.value)).firstOrNull;
    if (p == null || last == null || bad == null) {
      return EmdPage(
        head: EmdHead(w.nurseVitals, leading: const BackKey()),
        children: [EmdEmpty(w.nurseNothingHigh, obj: Obj.tick)],
      );
    }
    final isPressure = bad.key == Vital.upper || bad.key == Vital.lower, who = context.firstNameOf(p.name);
    final name = isPressure ? w.vitalPressure : context.vitalName(bad.key);
    final value = isPressure ? last.pressure! : context.say.number(bad.value, decimals: bad.key.decimals);
    final shown = isPressure ? '$name $value' : '$name ${context.vitalShown(bad.key, bad.value)}';
    final doctor = shortName(p.doctor);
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
            isPressure ? last.values[Vital.upper]! : bad.value,
            min: bad.key.least,
            max: isPressure ? 220 : bad.key.most,
            lo: isPressure ? Vital.upper.lo : bad.key.lo,
            hi: isPressure ? Vital.upper.hi : bad.key.hi,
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
