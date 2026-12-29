import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'group_controller.dart';

/// One list of things for all branches. Is this the same thing under another name?
class ChItemsScreen extends ConsumerStatefulWidget {
  const ChItemsScreen({super.key});

  @override
  ConsumerState<ChItemsScreen> createState() => _ChItemsScreenState();
}

class _ChItemsScreenState extends ConsumerState<ChItemsScreen> with Busy {
  Future<void> _say(Twin t, {required bool same}) async {
    if (!await attempt(() => ref.read(twinsProvider.notifier).say(t.id, same: same)) || !mounted) return;
    context.toast(same ? context.words.chainJoined : context.words.chainKept);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.chainItems,
      root: true,
      value: ref.watch(twinsProvider),
      retry: () => ref.invalidate(twinsProvider),
      panes: (context, all) {
        final open = [
              for (final t in all)
                if (t.same == null) t,
            ],
            done = [
              for (final t in all)
                if (t.same != null) t,
            ];
        final now = open.firstOrNull;
        return [
          Pane([
            if (now == null)
              EmdEmpty(w.chainAllJoined, obj: Obj.tick)
            else ...[
              const Center(child: EmdObject(Obj.box, size: 92)),
              const Gap(),
              Words.title(w.chainSame, center: true),
              const Gap(),
              EmdSlab(
                children: [
                  EmdRow(now.ours, sub: w.chainOurs, value: context.say.rupees(now.ourPrice)),
                  EmdRow(
                    now.theirs,
                    sub: now.branch,
                    value: context.say.rupees(now.theirPrice),
                    valueTone: now.theirPrice > now.ourPrice ? Tone.warn : Tone.plain,
                  ),
                ],
              ),
              const Gap(),
              EmdButton(w.chainYesSame, wide: true, onPressed: busy ? null : () => _say(now, same: true)),
              const Gap(),
              EmdButton.secondary(w.chainNotSame, wide: true, onPressed: busy ? null : () => _say(now, same: false)),
            ],
          ], flex: 3),
          Pane([
            if (open.length > 1 || done.isNotEmpty)
              EmdSection(w.chainThen(open.length > 1 ? open.length - 1 : 0), first: context.wide),
            if (open.length > 1 || done.isNotEmpty)
              EmdSlab(
                children: [
                  for (final t in [...open.skip(1), ...done])
                    EmdRow(
                      t.theirs,
                      sub: t.branch,
                      end: t.same == null ? null : EmdTick(on: t.same!),
                    ),
                ],
              ),
          ], flex: 2),
        ];
      },
    );
  }
}
