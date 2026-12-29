import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/money_book.dart';
import '../../../shared/owner_asks.dart';
import '../../../shared/role.dart';
import '../../../shared/rupees.dart';

/// One request with who asks and why. A no needs no reason, but the person who asked hears it.
class AskCard extends ConsumerStatefulWidget {
  const AskCard(this.ask, this.firm, {super.key});
  final OwnerAsk ask;
  final Firm firm;

  @override
  ConsumerState<AskCard> createState() => _AskCardState();
}

class _AskCardState extends ConsumerState<AskCard> with Busy {
  Future<void> _answer({required bool yes}) async {
    final w = context.words, a = widget.ask;
    if (!await attempt(() => ref.read(asksProvider(widget.firm).notifier).answer(a.id, yes: yes)) || !mounted) return;
    context.toast(yes ? w.ownerAllowed(a.who) : w.ownerRefused(a.who), kind: yes ? ToastKind.done : ToastKind.news);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = widget.ask;
    return EmdSlab.pad(
      children: [
        Center(child: EmdObject(a.kind.obj, size: 92)),
        const Gap(),
        Words.title(w.ownerAsk(a.kind.name), center: true),
        if (a.sum != null) EmdBig(context.say.rupees(a.sum!), center: true),
        const Gap.s(),
        Words(a.what, center: true),
        const Gap(),
        EmdRow(a.who, lead: EmdAvatar(initialsOf(a.who)), sub: '${context.roleName(a.role)}. ${a.why}'),
        const Gap(),
        EmdButtons([
          EmdButton.secondary(w.refuse, onPressed: busy ? null : () => _answer(yes: false)),
          EmdButton(w.allow, onPressed: busy ? null : () => _answer(yes: true)),
        ]),
        if (a.kind == AskKind.access) ...[const Gap(), EmdStateLine(w.ownerAccessWhat, icon: EmdIcons.eye)],
      ],
    );
  }
}
