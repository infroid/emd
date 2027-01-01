import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import 'calls_controller.dart';
import 'widgets/call_card.dart';

/// Who has no app and has to hear something by phone. The most urgent call stands on top.
class FdCallsScreen extends ConsumerStatefulWidget {
  const FdCallsScreen({super.key});

  @override
  ConsumerState<FdCallsScreen> createState() => _FdCallsScreenState();
}

class _FdCallsScreenState extends ConsumerState<FdCallsScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.deskCalls,
      root: true,
      value: ref.watch(openCallsProvider(RoleScope.of(context).firm)),
      retry: () => ref.invalidate(callsProvider),
      panes: (context, all) {
        final open = [
          for (final c in all)
            if (!c.isOver) c,
        ];
        final done = [
          for (final c in all)
            if (c.isOver) c,
        ];
        if (open.isEmpty) {
          return [
            Pane([EmdEmpty(w.deskNoCalls, obj: Obj.phone, words: w.deskNoCallsWhat)]),
          ];
        }
        final now = open.where((c) => c.id == _picked).firstOrNull ?? open.first;
        return [
          Pane([CallCard(now, key: ValueKey(now.id))], flex: 2),
          Pane([
            if (open.length > 1) EmdSection(w.deskThenCall, first: context.wide),
            EmdSlab(
              children: [
                for (final c in open)
                  if (c != now)
                    EmdRow(
                      c.name,
                      lead: EmdAvatar(initialsOf(c.name)),
                      sub: c.end == CallEnd.noAnswer
                          ? w.deskNoAnswerTimes(c.tries)
                          : w.deskCallWhy(c.kind.name, c.about),
                      subTone: c.kind == CallKind.worse
                          ? Tone.bad
                          : c.end == CallEnd.noAnswer
                          ? Tone.warn
                          : Tone.muted,
                      onPressed: () => setState(() => _picked = c.id),
                    ),
              ],
            ),
            if (done.isNotEmpty) ...[const Gap(), Words.small(w.deskReachedToday(done.length), center: true)],
          ], flex: 3),
        ];
      },
    );
  }
}
