import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../desk_controller.dart';

void openToken(BuildContext context, String id) => context.sheet<void>((_) => TokenSheet(id));

/// What the desk can do for one person in the queue.
class TokenSheet extends ConsumerStatefulWidget {
  const TokenSheet(this.id, {super.key});
  final String id;

  @override
  ConsumerState<TokenSheet> createState() => _TokenSheetState();
}

class _TokenSheetState extends ConsumerState<TokenSheet> with Busy {
  DeskKeeper get _desk => ref.read(deskProvider.notifier);

  Future<void> _do(Future<void> Function() act, String said) async {
    if (!await attempt(act) || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  Future<void> _moveUp(String id) async {
    final w = context.words;
    final reason = await context.askOne(w.deskWhyUp, const ['unwell', 'old', 'pregnant', 'baby'], say: w.deskReason);
    if (reason != null) await _do(() => _desk.moveUp(id), w.deskMovedUp(id));
  }

  Future<void> _unwell(String id) async {
    final w = context.words;
    final sure = await context.sure(
      w.deskUnwellSure,
      sub: w.deskUnwellWhat,
      signs: [SignItem(w.deskUnwellSos, icon: EmdIcons.telephone, tone: Tone.bad)],
      action: w.deskUnwellTell,
    );
    if (sure) await _do(() => _desk.set(id, unwell: true), w.deskUnwellTold);
  }

  Future<void> _cancel(String id) async {
    final w = context.words;
    if (await context.sure(w.deskCancelSure(id), sub: w.deskCancelWhat, action: w.deskCancelVisit)) {
      await _do(() => _desk.remove(id), w.deskCancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = ref.watch(deskProvider).value?.tokens.where((t) => t.id == widget.id).firstOrNull;
    if (t == null) return const SizedBox();
    final inside = t.state == TokenState.inside, here = t.here;
    return EmdSheet(
      title: '${t.id}, ${t.private ? w.deskPrivate : t.name}',
      sub: t.at == null ? w.deskWalkIn : w.deskBookedFor(context.say.clock(t.at!)),
      foot: [
        if (t.paid == Paid.due)
          EmdButton(w.deskTakeFee(context.say.money(t.fee * 100)), onPressed: () => _open('fdFee'))
        else if (!here && !inside)
          EmdButton(
            w.deskArrived,
            onPressed: busy ? null : () => _do(() => _desk.set(t.id, state: TokenState.waiting), w.deskIsHere(t.id)),
          ),
      ],
      children: [
        EmdKeys([
          if (!here && !inside && t.paid == Paid.due)
            KeyItem(
              w.deskHere,
              icon: EmdIcons.personCheck,
              onPressed: () => _do(() => _desk.set(t.id, state: TokenState.waiting), w.deskIsHere(t.id)),
            ),
          if (here) KeyItem(w.deskMoveUp, icon: EmdIcons.arrowUp, onPressed: () => _moveUp(t.id)),
          if (here)
            KeyItem(
              w.deskAway,
              icon: EmdIcons.hourglassSplit,
              onPressed: () => _do(() => _desk.set(t.id, state: TokenState.late), w.deskMarkedAway(t.id)),
            ),
          KeyItem(w.deskToken, icon: EmdIcons.qrCode, onPressed: () => _open('fdToken')),
          KeyItem(w.callVerb, icon: EmdIcons.telephone, onPressed: () => context.toast(w.deskCallPretend)),
          if (!inside) KeyItem(w.deskCancelVisit, icon: EmdIcons.xCircle, onPressed: () => _cancel(t.id)),
        ]),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              w.deskUnwell,
              icon: EmdIcons.heartPulse,
              danger: true,
              sub: t.unwell ? w.deskUnwellTold : w.deskUnwellWhat,
              onPressed: t.unwell ? null : () => _unwell(t.id),
            ),
          ],
        ),
      ],
    );
  }

  void _open(String page) {
    final id = widget.id, go = context;
    go.closeSheet<void>();
    go.open(page, {'id': id});
  }
}
