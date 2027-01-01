import 'dart:async';

import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/duty.dart';
import '../../shared/emd_look.dart';
import '../../shared/money_book.dart';
import '../../shared/owner_asks.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'owner_controller.dart';
import 'widgets/ask_card.dart';
import 'widgets/leave_rows.dart';
import 'widgets/look_note.dart';

/// What waits for a yes or a no. The first one whole, the others as a list.
class OwApproveScreen extends ConsumerStatefulWidget {
  const OwApproveScreen({super.key});

  @override
  ConsumerState<OwApproveScreen> createState() => _OwApproveScreenState();
}

class _OwApproveScreenState extends ConsumerState<OwApproveScreen> {
  String? _picked;
  final _card = GlobalKey();

  /// On a phone the card stands above the list, out of sight.
  void _pick(String id) {
    setState(() => _picked = id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_card.currentContext case final card?) unawaited(Scrollable.ensureVisible(card, duration: EmdMotion.move));
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm;
    final leaves = firm == Firm.own ? const <LeaveAsk>[] : ref.watch(openLeavesProvider);
    final until = ref.watch(emdLookProvider(firm)), looks = until != null && until.isAfter(context.say.now);
    return CarePage(
      w.ownerYesOrNo,
      root: true,
      value: ref.watch(asksProvider(firm)),
      retry: () => ref.invalidate(asksProvider(firm)),
      acts: [Act(w.ownerDecided, EmdIcons.clockHistory, () => context.open('owDecided'))],
      panes: (context, asks) {
        final all = asks.open;
        if (all.isEmpty && leaves.isEmpty) {
          return [
            Pane([
              if (looks) LookNote(firm, until),
              EmdEmpty(w.ownerNothing, obj: Obj.tick, words: w.ownerNothingWhat),
            ]),
          ];
        }
        final now = all.where((a) => a.id == _picked).firstOrNull ?? all.firstOrNull;
        return [
          if (now != null) Pane([if (looks) LookNote(firm, until), AskCard(now, firm, key: _card)], flex: 3),
          Pane([
            if (looks && now == null) LookNote(firm, until),
            if (leaves.isNotEmpty) ...[
              EmdSection(w.ownerDaysOff, first: context.wide || now == null),
              LeaveRows(leaves),
            ],
            if (all.length > 1) ...[
              EmdSection(w.ownerThen, first: context.wide && leaves.isEmpty),
              EmdSlab(
                children: [
                  for (final a in all)
                    if (a != now)
                      EmdRow(
                        w.ownerAsk(a.kind.name),
                        obj: a.kind.obj,
                        sub: a.who,
                        value: a.sum == null ? null : context.say.rupees(a.sum!),
                        onPressed: () => _pick(a.id),
                      ),
                ],
              ),
            ],
          ], flex: 2),
        ];
      },
    );
  }
}
