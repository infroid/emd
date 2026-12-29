import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// One thing that was found, and the numbers of the papers that say so.
class Point extends StatelessWidget {
  const Point(this.point, {super.key});
  final ResearchPoint point;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: WordParts([
      WordPart(point.text),
      for (final n in point.sources) WordPart(' [${context.say.number(n)}]', tone: Tone.muted),
    ]),
  );
}

/// The papers themselves, numbered as in the text. Each opens where it was published. Their titles are long and for experts, so a screen
/// reader says them and the page shows who published it.
class Papers extends ConsumerWidget {
  const Papers(this.papers, {super.key});
  final List<ResearchSource> papers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, say = context.say;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.researchPapers),
        EmdSlab(
          children: [
            for (final (i, p) in papers.indexed)
              EmdRow(
                p.publisher,
                lang: 'en',
                lead: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 20),
                  child: Words('${say.number(i + 1)}.', tone: Tone.muted),
                ),
                sub: '${w.researchDesign(p.design.name)}, ${p.year}',
                end: const Ic(EmdIcons.boxArrowUpRight, size: 18),
                opens: false,
                say: '${w.researchPaper(i + 1)}: ${p.title}, ${p.publisher}, ${p.year}',
                onPressed: () => ref.read(phoneToolsProvider).openPage(Uri.parse(p.url)),
              ),
          ],
        ),
      ],
    );
  }
}
