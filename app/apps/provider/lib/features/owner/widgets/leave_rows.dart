import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/duty.dart';
import '../../../shared/log.dart';

/// Who asks for free days. A press shows why, and the yes or no goes into the plan of the week.
class LeaveRows extends StatelessWidget {
  const LeaveRows(this.leaves, {super.key});
  final List<LeaveAsk> leaves;

  @override
  Widget build(BuildContext context) {
    final say = context.say;
    return EmdSlab(
      children: [
        for (final l in leaves)
          EmdRow(
            l.person,
            obj: Obj.calendar,
            sub: l.first == l.last ? say.date(l.first) : context.words.ownerFromTo(say.date(l.first), say.date(l.last)),
            subTone: Tone.warn,
            onPressed: () => context.sheet<void>((_) => _LeaveSheet(l)),
          ),
      ],
    );
  }
}

class _LeaveSheet extends ConsumerStatefulWidget {
  const _LeaveSheet(this.ask);
  final LeaveAsk ask;

  @override
  ConsumerState<_LeaveSheet> createState() => _LeaveSheetState();
}

class _LeaveSheetState extends ConsumerState<_LeaveSheet> with Busy {
  Future<void> _answer({required bool yes}) async {
    final w = context.words, l = widget.ask, today = context.say.now.indiaDay;
    final ok = await attempt(
      () => ref.read(dutyProvider.notifier).decide(l, today, yes: yes),
      log: (LogKind.access, w.logSaid(yes ? 'yes' : 'no', '${w.ownerDaysOff}, ${l.person}')),
    );
    if (!ok || !mounted) return;
    context
      ..toast(yes ? w.ownerLeaveYes(l.person) : w.ownerRefused(l.person), kind: yes ? ToastKind.done : ToastKind.news)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, l = widget.ask, say = context.say;
    ref.watch(dutyProvider);
    return EmdSheet(
      title: l.person,
      sub: l.why,
      foot: [
        EmdButton(w.allow, onPressed: busy ? null : () => _answer(yes: true)),
        EmdButton.quiet(w.refuse, onPressed: busy ? null : () => _answer(yes: false)),
      ],
      children: [
        EmdSlab(
          children: [
            EmdRow(w.ownerFirstDay, obj: Obj.calendar, value: say.date(l.first, weekday: true)),
            EmdRow(w.ownerLastDay, obj: Obj.calendar, value: say.date(l.last, weekday: true)),
            if (l.takes case final other?) EmdRow(w.ownerTakesOver, obj: Obj.people, value: other),
          ],
        ),
      ],
    );
  }
}
