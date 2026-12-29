import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/research_fit.dart';
import 'research_words.dart';
import 'widgets/topics_sheet.dart';

/// New studies on what the person has, and safety notices about their medicines. Both are picked on the phone.
class ResearchScreen extends ConsumerWidget {
  const ResearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, language = context.say.locale;
    return EmdPage(
      head: EmdHead(
        w.researchTitle,
        leading: const BackKey(),
        trailing: [
          EmdKey(
            EmdIcons.sliders,
            label: w.researchTopics,
            onPressed: () => context.sheet<void>((_) => const TopicsSheet()),
          ),
        ],
      ),
      foot: EmdFoot(note: w.researchOnPhone, children: const []),
      children: [
        AsyncView(
          ref.watch(myResearchProvider(language)),
          onRetry: () => ref
            ..invalidate(researchProvider(language))
            ..invalidate(medicalIdProvider),
          rows: 2,
          builder: (_, studies) => _Studies(studies),
        ),
        EmdSection(w.researchSafety),
        _Notices(language),
      ],
    );
  }
}

class _Studies extends ConsumerWidget {
  const _Studies(this.studies);
  final List<ResearchItem> studies;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, opened = ref.watch(openedStudiesProvider);
    if (studies.isEmpty) {
      return EmdEmpty(
        w.researchNone,
        obj: Obj.report,
        action: w.researchTopics,
        onAction: () => context.sheet<void>((_) => const TopicsSheet()),
      );
    }
    final fresh = studies.where((s) => !opened.contains(s.id)).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Words.title(fresh == 0 ? w.researchAllRead : w.researchNew(fresh)),
        const Gap.slab(),
        EmdSlab(
          children: [
            for (final s in studies)
              EmdRow(
                context.titleOf(s.title, sample: s.sample),
                obj: studyObj(s),
                sub: w.researchSure(s.strength.name),
                news: !opened.contains(s.id),
                onPressed: () => context.open('researchDetail', {'id': s.id}),
              ),
          ],
        ),
      ],
    );
  }
}

/// Only what is about an ingredient the person takes.
class _Notices extends ConsumerWidget {
  const _Notices(this.language);
  final String language;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    ref.watch(myNoticesProvider(language)),
    onRetry: () => ref
      ..invalidate(safetyNoticesProvider(language))
      ..invalidate(medicinesProvider),
    rows: 1,
    builder: (context, notices) {
      final w = context.words;
      return EmdSlab(
        children: [
          if (notices.isEmpty) EmdRow(w.researchNoNotice, obj: Obj.pillbottle, sub: w.researchCheckedNow),
          for (final n in notices)
            EmdRow(
              context.titleOf(n.title, sample: n.sample),
              obj: Obj.bell,
              sub: n.ingredients.join(', '),
              subTone: Tone.warn,
              onPressed: () => context.sheet<void>((_) => _NoticeSheet(n)),
            ),
        ],
      );
    },
  );
}

class _NoticeSheet extends ConsumerWidget {
  const _NoticeSheet(this.notice);
  final SafetyNotice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, n = notice;
    return EmdSheet(
      title: context.titleOf(n.title, sample: n.sample),
      sub: context.say.date(n.publishedOn, year: true),
      foot: [
        EmdButton.secondary(
          w.researchOpenNotice,
          icon: EmdIcons.boxArrowUpRight,
          onPressed: () => ref.read(phoneToolsProvider).openPage(Uri.parse(n.sourceUrl)),
        ),
      ],
      children: [
        Words(n.summary),
        const Gap(),
        EmdNote(w.researchNeverAlone, tone: Tone.warn),
      ],
    );
  }
}
