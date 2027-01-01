import 'package:emd_data/emd_data.dart' show Offline;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/care_page.dart';
import '../../../shared/money_book.dart';
import '../../../shared/owner_asks.dart';
import '../../../shared/people.dart';
import '../../../shared/queue.dart';
import '../../../shared/role.dart';
import '../../../shared/rupees.dart';
import '../week_controller.dart';

/// [person]: with the way to the page of the person. Left out where that page is open already.
void openToken(BuildContext context, String id, {bool person = true}) =>
    context.sheet<void>((_) => TokenSheet(id, person: person));

/// What the desk can do for one person in the queue.
class TokenSheet extends ConsumerStatefulWidget {
  const TokenSheet(this.id, {super.key, this.person = true});
  final String id;
  final bool person;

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
    if (!sure || !mounted) return;
    var alone = false;
    final ok = await attempt(() async {
      try {
        await _desk.alarm(id);
      } on Offline {
        alone = true;
      }
    });
    if (!ok || !mounted) return;
    if (alone) return context.toast(w.deskTellYourself, kind: ToastKind.news);
    context
      ..toast(w.deskUnwellTold)
      ..closeSheet<void>();
  }

  /// What was paid goes back, and the owner says yes to that first.
  Future<void> _cancel(Token t) async {
    final w = context.words, role = RoleScope.of(context), asks = ref.read(asksProvider(role.firm).notifier);
    if (!await context.sure(
      w.deskCancelSure(t.id),
      sub: t.paid > 0 ? w.deskCancelPaid(context.say.rupees(t.paid)) : w.deskCancelWhat,
      action: w.deskCancelVisit,
    )) {
      return;
    }
    await _do(() async {
      await _desk.remove(t.id);
      if (t.paid > 0) {
        await asks.add(
          AskKind.refund,
          seatOf(role).person,
          role,
          w.deskVisitToday,
          w.deskCancelled,
          about: t.shown,
          no: t.id,
          sum: t.paid,
        );
      }
    }, w.deskCancelled);
  }

  /// Called twice and not there: a new time, with the person taken along.
  void _newTime(Person? p) {
    ref.read(bookingForProvider.notifier).take(p);
    final go = context;
    go.closeSheet<void>();
    go.goTo('fdWeek');
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = ref.watch(deskProvider).value?.tokens.where((t) => t.id == widget.id).firstOrNull;
    ref.watch(asksProvider(RoleScope.of(context).firm));
    if (t == null) return const SizedBox();
    final who = ref.watch(peopleProvider).value?.where((p) => p.id == t.person).firstOrNull;
    final inside = t.state == TokenState.inside, here = t.here, left = t.state == TokenState.done;
    return EmdSheet(
      title: '${t.id}, ${t.private ? w.deskPrivate : t.name}',
      sub: t.at == null ? w.deskWalkIn : w.deskBookedFor(context.say.clock(t.at!)),
      foot: [
        if (t.open > 0)
          EmdButton(w.deskTakeFee(context.say.rupees(t.open)), onPressed: () => _open('fdFee'))
        else if (!here && !inside && !left)
          EmdButton(
            w.deskArrived,
            onPressed: busy ? null : () => _do(() => _desk.set(t.id, state: TokenState.waiting), w.deskIsHere(t.id)),
          ),
      ],
      children: [
        EmdKeys([
          if (!here && !inside && !left && t.open > 0)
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
          if (t.state == TokenState.late)
            KeyItem(w.deskNewTime, icon: EmdIcons.calendar4, onPressed: () => _newTime(who)),
          KeyItem(w.callVerb, icon: EmdIcons.telephone, onPressed: () => context.toast(w.deskCallPretend)),
          if (!inside && !left) KeyItem(w.deskCancelVisit, icon: EmdIcons.xCircle, onPressed: () => _cancel(t)),
        ]),
        const Gap.slab(),
        EmdSlab(
          children: [
            if (widget.person && who != null && !t.private)
              EmdRow('${who.name}, ${who.age}', obj: Obj.people, onPressed: () => _person(who)),
            if (t.paid > 0)
              EmdRow(
                w.deskReceipt,
                obj: Obj.receipt,
                value: context.say.rupees(t.paid),
                onPressed: () => _open('fdReceipt'),
              ),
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

  void _person(Person p) => _open('fdPerson', p.id);

  void _open(String page, [String? id]) {
    final to = id ?? widget.id, go = context;
    go.closeSheet<void>();
    go.open(page, {'id': to});
  }
}
