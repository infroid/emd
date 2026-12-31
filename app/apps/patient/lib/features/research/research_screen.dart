import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/research_fit.dart';
import 'research_words.dart';
import 'widgets/ask_topics.dart';
import 'widgets/notices.dart';
import 'widgets/topics_sheet.dart';

/// What does science say today about what I have? The read of today, then all pages that fit, then safety notices about the medicines.
/// Everything is picked on the phone, and only after a yes. The studies are about adults, so a child gets the notices alone.
class ResearchScreen extends ConsumerWidget {
  const ResearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, language = context.say.locale, child = ref.watch(isAdultProvider).value == false;
    if (!child && ref.watch(readTopicsProvider) == null) return const AskTopics();
    return EmdPage(
      head: EmdHead(
        w.researchTitle,
        leading: const BackKey(),
        trailing: [
          if (!child)
            EmdKey(
              EmdIcons.sliders,
              label: w.researchTopics,
              onPressed: () => context.sheet<void>((_) => const TopicsSheet()),
            ),
        ],
      ),
      children: [
        if (!child)
          AsyncView(
            ref.watch(myResearchProvider(language)),
            onRetry: () => ref
              ..invalidate(researchProvider(language))
              ..invalidate(medicalIdProvider),
            rows: 2,
            builder: (_, reads) => _Reads(reads),
          ),
        const Notices(),
      ],
    );
  }
}

class _Reads extends ConsumerWidget {
  const _Reads(this.reads);
  final List<ResearchItem> reads;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, mine = ref.watch(myConditionsProvider).value ?? const <Condition>{};
    if (reads.isEmpty) {
      return EmdEmpty(
        mine.isEmpty ? w.researchNoTopic : w.researchNone,
        obj: Obj.report,
        action: w.researchTopics,
        onAction: () => context.sheet<void>((_) => const TopicsSheet()),
      );
    }
    final opened = ref.watch(openedReadsProvider), today = ref.watch(todaysReadProvider(context.say.locale)).value;
    final others = {
      for (final c in Condition.values)
        if (mine.contains(c)) c: reads.where((r) => r.conditions.contains(c.id) && r.id != today?.id).toList(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (today != null)
          _Today(today, fresh: isNewRead(today, opened))
        else
          EmdDial.plain(
            label: w.researchAllRead,
            children: [const EmdDone(size: 72), const SizedBox(height: 12), DiscTitle(w.researchAllRead)],
          ),
        for (final MapEntry(key: condition, value: pages) in others.entries)
          if (pages.isNotEmpty) ...[
            EmdSection(w.researchCondition(condition.name)),
            EmdSlab(
              children: [
                for (final r in pages)
                  EmdRow(
                    r.title,
                    obj: r.obj,
                    sub: context.sureOf(r),
                    news: isNewRead(r, opened),
                    onPressed: () => context.open('researchDetail', {'id': r.id}),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

/// The disc is the button. The question stands under it, because a question does not fit on a disc.
class _Today extends StatelessWidget {
  const _Today(this.read, {required this.fresh});
  final ResearchItem read;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final w = context.words, action = fresh ? w.researchRead : w.researchReadAgain;
    return Column(
      children: [
        EmdDial.plain(
          label: '$action: ${read.title}',
          onPressed: () => context.open('researchDetail', {'id': read.id}),
          children: [EmdObject(read.obj, size: 84), DiscAction(action)],
        ),
        const Gap(),
        Words.title(read.title, center: true),
      ],
    );
  }
}
