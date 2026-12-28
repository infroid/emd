import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'owner_controller.dart';
import 'widgets/ask_card.dart';

/// What waits for a yes or a no. The first one whole, the others as a list.
class OwApproveScreen extends ConsumerStatefulWidget {
  const OwApproveScreen({super.key});

  @override
  ConsumerState<OwApproveScreen> createState() => _OwApproveScreenState();
}

class _OwApproveScreenState extends ConsumerState<OwApproveScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.ownerYesOrNo,
      root: RoleScope.of(context) == StaffRole.owner,
      value: ref.watch(asksProvider),
      retry: () => ref.invalidate(asksProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.ownerNothing, obj: Obj.tick, words: w.ownerNothingWhat)]),
          ];
        }
        final now = all.where((a) => a.id == _picked).firstOrNull ?? all.first;
        return [
          Pane([AskCard(now)], flex: 3),
          Pane([
            if (all.length > 1) ...[
              EmdSection(w.ownerThen, first: context.wide),
              EmdSlab(
                children: [
                  for (final a in all)
                    if (a != now)
                      EmdRow(
                        w.ownerAsk(a.kind.name),
                        obj: a.obj,
                        sub: a.who,
                        value: a.sum == null ? null : context.say.money(a.sum! * 100),
                        onPressed: () => setState(() => _picked = a.id),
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
