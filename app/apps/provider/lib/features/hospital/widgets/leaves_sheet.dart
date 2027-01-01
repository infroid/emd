import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/duty.dart';
import '../../../shared/log.dart';
import '../../../shared/patient_words.dart';

/// Who asks for free days, or gives a shift to somebody else. A yes changes the plan of the week at once, and the person sees it.
class LeavesSheet extends ConsumerStatefulWidget {
  const LeavesSheet({super.key});

  @override
  ConsumerState<LeavesSheet> createState() => _LeavesSheetState();
}

class _LeavesSheetState extends ConsumerState<LeavesSheet> with Busy {
  Future<void> _say(LeaveAsk ask, {required bool yes}) {
    final w = context.words, today = context.say.now.indiaDay;
    return attempt(
      () => ref.read(dutyProvider.notifier).decide(ask, today, yes: yes),
      log: (LogKind.access, w.logSaid(yes ? 'yes' : 'no', w.logDaysOff(ask.person))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        asks = ref.watch(dutyProvider).value?.waiting ?? const <LeaveAsk>[],
        day = context.say.date;
    return EmdSheet(
      title: w.hospitalLeaveTitle,
      children: [
        if (asks.isEmpty) EmdEmpty(w.hospitalNoLeave, obj: Obj.roster),
        for (final a in asks) ...[
          EmdSlab.pad(
            children: [
              EmdRow(
                a.person,
                lead: PatientFace(a.person),
                sub: a.first == a.last ? day(a.first) : '${day(a.first)} - ${day(a.last)}',
              ),
              if (a.takes case final other?) Words.small(w.hospitalTakes(other)),
              if (a.why.isNotEmpty) Words.small(a.why),
              const Gap(),
              EmdButtons([
                EmdButton(w.yes, onPressed: busy ? null : () => _say(a, yes: true)),
                EmdButton.secondary(w.no, onPressed: busy ? null : () => _say(a, yes: false)),
              ]),
            ],
          ),
          const Gap(),
        ],
      ],
    );
  }
}
