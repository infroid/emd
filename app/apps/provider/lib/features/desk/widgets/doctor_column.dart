import 'package:emd_data/emd_data.dart' show connectionProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/queue.dart';
import '../../../shared/rupees.dart';
import 'token_sheet.dart';

/// The queue of one doctor: the whole day as one line, who is inside, who comes next, and who has left without paying.
class DoctorColumn extends ConsumerWidget {
  const DoctorColumn(this.line, {super.key});
  final String line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, day = ref.watch(deskProvider).requireValue;
    final d = day.doctors.firstWhere((d) => d.id == line),
        inside = day.inside(d),
        queue = day.queue(d),
        owing = day.owing(d);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(
          d.name,
          lead: EmdAvatar(initialsOf(d.name), pic: pictureOf(d.name)),
          sub: d.lateBy == 0 ? w.deskOnTime(d.subject) : w.deskLateBy(d.lateBy),
          subTone: d.lateBy == 0 ? Tone.muted : Tone.warn,
          onPressed: () => context.open('fdLate', {'id': d.id}),
        ),
        const Gap.s(),
        EmdDayBar(_parts(day, d), label: w.deskBarSay(d.seen, day.waiting(d), d.free.length)),
        const Gap.slab(),
        if (inside != null) ...[
          EmdSlab(
            children: [
              EmdRow(
                inside.private ? w.deskPrivate : inside.name,
                lead: TokenBadge(inside, on: true),
                sub: w.deskInside,
                subTone: Tone.act,
                onPressed: () => openToken(context, inside.id),
              ),
            ],
          ),
          const Gap(),
        ],
        if (queue.isEmpty)
          EmdEmpty(w.deskNobody, obj: Obj.people)
        else
          EmdSlab(children: [for (final t in queue) TokenRow(t)]),
        if (owing.isNotEmpty) ...[
          EmdSection(w.tillDue),
          EmdSlab(children: [for (final t in owing) TokenRow(t)]),
        ],
      ],
    );
  }

  static List<BarPart> _parts(DeskDay day, DoctorLine d) {
    final done = d.seen + day.of(d).where((t) => t.state == TokenState.done).length;
    final late = d.missed + day.of(d).where((t) => t.state == TokenState.late).length;
    final booked = day.of(d).where((t) => t.state == TokenState.booked).length, wait = day.waiting(d);
    final now = day.inside(d) == null ? 0 : 1, open = d.places - done - late - booked - wait - now;
    return [
      for (var i = 0; i < done; i++) BarPart.done,
      for (var i = 0; i < late; i++) BarPart.bad,
      for (var i = 0; i < now; i++) BarPart.now,
      for (var i = 0; i < wait; i++) BarPart.waiting,
      for (var i = 0; i < booked; i++) BarPart.later,
      for (var i = 0; i < open; i++) BarPart.open,
    ];
  }
}

/// The number of a person as it is called out.
class TokenBadge extends StatelessWidget {
  const TokenBadge(this.token, {super.key, this.on = false});
  final Token token;
  final bool on;

  @override
  Widget build(BuildContext context) => EmdAvatar(token.id);
}

class TokenRow extends StatelessWidget {
  const TokenRow(this.token, {super.key});
  final Token token;

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = token, late = t.state == TokenState.late;
    final when = t.at == null ? w.deskWalkIn : context.say.clock(t.at!);
    return EmdRow(
      t.private ? w.deskPrivate : t.name,
      lead: TokenBadge(t),
      sub: t.unwell
          ? w.deskUnwellTold
          : late
          ? w.deskCalledTwice
          : t.state == TokenState.booked
          ? w.deskNotHere
          : [when, if (t.why.isNotEmpty) t.why].join(', '),
      subTone: t.unwell || late ? Tone.bad : Tone.muted,
      end: t.owes ? EmdStatus(context.say.rupees(t.open), tone: Tone.warn) : null,
      opens: true,
      onPressed: () => openToken(context, t.id),
    );
  }
}

/// One tap calls the next one. The phone, the screen in the waiting room and the voice say the same number. Without internet none of them
/// hears it, and somebody has to call.
class CallNext extends ConsumerStatefulWidget {
  const CallNext(this.line, {super.key});
  final String line;

  @override
  ConsumerState<CallNext> createState() => _CallNextState();
}

class _CallNextState extends ConsumerState<CallNext> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, day = ref.watch(deskProvider).requireValue;
    final d = day.doctors.firstWhere((d) => d.id == widget.line), next = day.next(d);
    return EmdButton(
      next == null ? w.deskNobodyNext : w.deskCall(next.id),
      icon: EmdIcons.volumeUp,
      // a computer shows one for each room, beside the violet key of the page
      kind: context.wide ? ButtonKind.secondary : ButtonKind.primary,
      wide: true,
      onPressed: next == null || busy ? null : () => _call(d, next),
    );
  }

  Future<void> _call(DoctorLine d, Token next) async {
    if (!await attempt(() => ref.read(deskProvider.notifier).callNext(d)) || !mounted) return;
    final w = context.words, alone = ref.read(connectionProvider).offline;
    context.toast(
      alone ? w.deskCallAloud(next.id, d.room) : w.deskCalled(next.id, d.room),
      kind: ToastKind.news,
      icon: EmdIcons.volumeUp,
    );
  }
}
