import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/research_fit.dart';
import '../../shared/visit_words.dart';
import 'research_words.dart';

/// One study: how sure it is first, then what it found, in how many people, and what nobody knows yet.
class ResearchDetailScreen extends ConsumerWidget {
  const ResearchDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, language = context.say.locale, all = ref.watch(researchProvider(language));
    final study = all.value?.items.where((s) => s.id == id).firstOrNull;
    return EmdPage(
      head: EmdHead(
        w.researchStudy,
        leading: const BackKey(),
        trailing: [
          if (study != null)
            EmdKey(
              EmdIcons.boxArrowUpRight,
              label: w.researchOpen,
              onPressed: () => unawaited(ref.read(phoneToolsProvider).openPage(Uri.parse(study.sourceUrl))),
            ),
        ],
      ),
      foot: study == null ? null : EmdFoot(note: w.researchNeverAlone, children: const [_Ask()]),
      children: [
        AsyncView(
          all,
          onRetry: () => ref.invalidate(researchProvider(language)),
          builder: (context, _) => study == null
              ? EmdEmpty(
                  w.researchGone,
                  obj: Obj.report,
                  action: w.researchTitle,
                  onAction: () => context.backTo('research'),
                )
              : _Study(study),
        ),
      ],
    );
  }
}

/// The main doctor, or a doctor to be found.
class _Ask extends ConsumerWidget {
  const _Ask();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doctor = ref.watch(personProvider).value?.mainDoctor;
    return doctor == null
        ? EmdButton(context.words.researchFindDoctor, onPressed: () => context.open('doctors'))
        : EmdButton(
            context.words.researchAsk(shortName(doctor.name)),
            onPressed: () => context.open('chat', {'id': doctor.id}),
          );
  }
}

class _Study extends ConsumerStatefulWidget {
  const _Study(this.study);
  final ResearchItem study;

  @override
  ConsumerState<_Study> createState() => _StudyState();
}

class _StudyState extends ConsumerState<_Study> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(openedStudiesProvider.notifier).opened(widget.study.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, s = widget.study, sure = w.researchSure(s.strength.name), by = s.checkedBy;
    final level = s.strength.index + 1, levels = EvidenceStrength.values.length, day = context.say.date(s.checkedOn);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: EmdDial.parts(
            [for (var i = 0; i < levels; i++) i < level ? RingPart.done : RingPart.todo],
            size: 200,
            label: w.researchSaySure(sure, level, levels),
            children: [EmdObject(studyObj(s), size: 64), DiscTitle(sure)],
          ),
        ),
        const Gap(),
        Words.title(context.titleOf(s.title, sample: s.sample), center: true),
        const Gap.s(),
        Words(s.summary, tone: Tone.muted, center: true),
        const Gap(),
        EmdFacts([
          (context.say.number(s.studies), w.researchStudies(s.studies)),
          (context.say.number(s.people), w.researchPeople),
          (w.researchOf(s.studiesFromIndia, s.studies), w.researchIndia),
        ]),
        const Gap(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.researchNotKnown, s.notKnown),
              FactLine(w.researchCheckedBy, by == null ? w.researchCheckedNobody : '$by, $day'),
              if (s.soldInIndia == false) FactLine(w.researchInIndia, w.researchNotSold, Tone.warn),
            ]),
          ],
        ),
        EmdMore(
          w.researchMore,
          quiet: true,
          children: [
            EmdFactLines([
              FactLine(w.researchWho, s.whoWasStudied),
              FactLine(w.researchKind, w.researchDesign(s.design.name)),
              FactLine(w.researchPublished, context.say.date(s.publishedOn, year: true)),
            ]),
          ],
        ),
      ],
    );
  }
}
