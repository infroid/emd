import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'ask_controller.dart';
import 'brief_controller.dart';
import 'widgets/brief_row.dart';
import 'widgets/last_night.dart';

/// What is this morning about? Last night, at most five lines, and at most three questions.
class BriefScreen extends ConsumerStatefulWidget {
  const BriefScreen({super.key});

  @override
  ConsumerState<BriefScreen> createState() => _BriefScreenState();
}

class _BriefScreenState extends ConsumerState<BriefScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(Future.microtask(() => mounted ? ref.read(phoneSettingsProvider.notifier).sawBrief() : null));
  }

  void _again() => ref
    ..invalidate(medicinesProvider)
    ..invalidate(visitsProvider)
    ..invalidate(notificationsProvider)
    ..invalidate(medicalIdProvider)
    ..invalidate(researchProvider);

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = context.say.now, brief = ref.watch(briefProvider(context.say.locale));
    final questions = ref.watch(questionsProvider).length, answered = ref.watch(answersProvider).isNotEmpty;
    return EmdPage(
      head: EmdBigHead(
        now.minuteOfDay < 720 ? w.briefGoodMorning : w.briefTitle,
        over: context.say.longDay(now),
        trailing: const BackKey(close: true),
      ),
      foot: questions == 0
          ? null
          : EmdFoot(
              children: [
                EmdButton(
                  answered ? w.briefChange : w.briefQuestions(questions),
                  onPressed: () => context.open('briefAsk'),
                ),
              ],
            ),
      children: [
        const LastNight(),
        EmdSection(w.today),
        AsyncView(
          brief,
          onRetry: _again,
          builder: (_, brief) => _Today(brief, onRetry: _again),
        ),
      ],
    );
  }
}

class _Today extends ConsumerWidget {
  const _Today(this.brief, {required this.onRetry});
  final Brief brief;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // without a connection the page has a line with a button of its own
    final w = context.words, offline = ref.watch(connectionProvider.select((c) => c.offline));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (brief.cut || brief.noMessages)
          EmdStateLine(
            brief.cut ? w.briefCut : w.briefNoMessages,
            icon: EmdIcons.cloudSlash,
            action: offline ? null : w.tryAgain,
            onAction: onRetry,
          ),
        if (brief.lines.isNotEmpty)
          EmdSlab(children: brief.lines.map(BriefRow.new).toList())
        else if (!brief.cut && !brief.noMessages)
          EmdSlab(children: [EmdRow(w.briefNothing, obj: Obj.tick)]),
      ],
    );
  }
}
