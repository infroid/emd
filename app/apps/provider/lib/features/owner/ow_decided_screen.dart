import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/owner_asks.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';

/// Every yes and no of the owner, the newest first. None can be changed: a mistake is a new entry.
class OwDecidedScreen extends ConsumerStatefulWidget {
  const OwDecidedScreen({super.key});

  @override
  ConsumerState<OwDecidedScreen> createState() => _OwDecidedScreenState();
}

class _OwDecidedScreenState extends ConsumerState<OwDecidedScreen> {
  AskKind? _kind;

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm;
    return CarePage(
      w.ownerDecided,
      value: ref.watch(asksProvider(firm)),
      retry: () => ref.invalidate(asksProvider(firm)),
      panes: (context, all) {
        final kinds = {for (final a in all.decided) a.kind};
        final shown = [
          for (final a in all.decided)
            if (_kind == null || a.kind == _kind) a,
        ];
        if (shown.isEmpty) {
          return [
            Pane([EmdEmpty(w.ownerNoDecided, obj: Obj.tick)]),
          ];
        }
        return [
          Pane([
            if (kinds.length > 1) ...[
              EmdPills<AskKind?>(
                label: w.ownerShow,
                slide: true,
                options: [(null, w.ownerAll), for (final k in kinds) (k, w.ownerAsk(k.name))],
                chosen: {_kind},
                onChanged: (k) => setState(() => _kind = k),
              ),
              const Gap(),
            ],
            for (final (i, day) in {for (final a in shown) a.saidAt!.indiaDay}.indexed) ...[
              EmdSection(context.say.onDay(day), first: i == 0),
              EmdSlab(
                children: [
                  for (final a in shown)
                    if (a.saidAt!.indiaDay == day) _row(context, a),
                ],
              ),
            ],
          ]),
        ];
      },
    );
  }

  Widget _row(BuildContext context, OwnerAsk a) {
    final w = context.words;
    return EmdRow(
      [w.ownerAsk(a.kind.name), if (a.sum != null) context.say.rupees(a.sum!)].join(', '),
      obj: a.kind.obj,
      sub: '${a.yes! ? w.ownerYes : w.ownerNo}, ${a.who}',
      subTone: a.yes! ? Tone.act : Tone.muted,
      when: context.say.time(a.saidAt!),
      onPressed: () => context.sheet<void>((_) => _DecisionSheet(a)),
    );
  }
}

class _DecisionSheet extends StatelessWidget {
  const _DecisionSheet(this.ask);
  final OwnerAsk ask;

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = ask;
    return EmdSheet(
      title: w.ownerAsk(a.kind.name),
      sub: a.what,
      children: [
        if (a.sum != null) ...[
          EmdBig(context.say.rupees(a.sum!), over: a.about.isEmpty ? null : a.about, center: true),
          const Gap(),
        ],
        EmdTimeline([
          Stop(w.ownerAskedIt(a.who), sub: '${context.say.dayTime(a.at)}. ${a.why}'),
          Stop(
            a.by.isNotEmpty ? w.ownerSaid(a.yes! ? 'yes' : 'no', a.by) : (a.yes! ? w.ownerYouYes : w.ownerYouNo),
            sub: context.say.dayTime(a.saidAt!),
          ),
          if (a.yes!) Stop(w.ownerDid(a.kind.name), sub: a.kind == AskKind.refund ? w.payWay(a.way.name) : null),
        ]),
      ],
    );
  }
}
