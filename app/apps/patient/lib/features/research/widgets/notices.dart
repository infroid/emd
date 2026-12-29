import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../research_words.dart';

/// Safety notices, only what is about an ingredient the person takes. They do not wait for a choice of topics.
class Notices extends ConsumerWidget {
  const Notices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, language = context.say.locale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.researchSafety),
        AsyncView(
          ref.watch(myNoticesProvider(language)),
          onRetry: () => ref
            ..invalidate(safetyNoticesProvider(language))
            ..invalidate(medicinesProvider),
          rows: 1,
          builder: (context, notices) => EmdSlab(
            children: [
              if (notices.isEmpty) EmdRow(w.researchNoNotice, obj: Obj.pillbottle),
              for (final n in notices)
                EmdRow(
                  context.noticeTitle(n),
                  obj: Obj.bell,
                  sub: n.ingredients.join(', '),
                  subTone: Tone.warn,
                  onPressed: () => context.sheet<void>((_) => _NoticeSheet(n)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NoticeSheet extends ConsumerWidget {
  const _NoticeSheet(this.notice);
  final SafetyNotice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, n = notice;
    return EmdSheet(
      title: context.noticeTitle(n),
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
