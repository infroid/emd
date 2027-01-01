import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/research_fit.dart';
import '../../shared/visit_words.dart';
import 'research_words.dart';
import 'widgets/papers.dart';

/// One page that we wrote from several papers: how sure it is, the answer, what was found and in which paper, what nobody knows yet, and
/// the papers themselves.
class ResearchDetailScreen extends ConsumerWidget {
  const ResearchDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, language = context.say.locale, all = ref.watch(researchProvider(language));
    final read = all.value?.items.where((s) => s.id == id).firstOrNull;
    return EmdPage(
      head: EmdHead(w.researchTitle, leading: const BackKey()),
      foot: read == null ? null : const EmdFoot(children: [_Ask()]),
      children: [
        AsyncView(
          all,
          onRetry: () => ref.invalidate(researchProvider(language)),
          builder: (context, _) => read == null
              ? EmdEmpty(
                  w.researchGone,
                  obj: Obj.report,
                  action: w.researchTitle,
                  onAction: () => context.backTo('research'),
                )
              : _Page(read),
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

class _Page extends ConsumerStatefulWidget {
  const _Page(this.read);
  final ResearchItem read;

  @override
  ConsumerState<_Page> createState() => _PageState();
}

class _PageState extends ConsumerState<_Page> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(openedReadsProvider.notifier).opened(widget.read.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, say = context.say, r = widget.read, sure = context.sureOf(r), india = r.studiesFromIndia;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // a server for real patients never sends a page that nobody signed. For a clinician to confirm: the whole page.
        if (r.checkedBy == null) EmdNote(w.researchDraft, icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
        EmdDial.plain(label: _sayHowSure(sure), children: [EmdObject(r.obj, size: 64), DiscTitle(sure)]),
        const Gap(),
        Words.page(r.title, center: true),
        const Gap.s(),
        Words(r.answer, center: true),
        const Gap.group(),
        EmdFacts([
          (say.number(r.studies), w.researchStudies(r.studies)),
          (say.number(r.people), w.researchPeople),
          (india == null ? w.researchNotSaid : w.researchOf(india, r.studies), w.researchIndia),
        ]),
        if (r.askFirst != null) ...[const Gap.group(), EmdNote(r.askFirst, title: w.researchAskFirst, tone: Tone.warn)],
        EmdSection(w.researchFound),
        EmdSlab.pad(children: [for (final p in r.points) Point(p)]),
        const Gap(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              if (r.change != null) FactLine(w.researchChange, r.change!),
              FactLine(w.researchNotKnown, r.notKnown),
              FactLine(w.researchWho, r.whoWasStudied),
              if (r.gradedIn != null) FactLine(w.researchGradedIn, w.researchPaper(r.gradedIn!)),
              if (r.checkedBy != null) FactLine(w.researchCheckedBy, _checked(context, r)),
            ]),
          ],
        ),
        Papers(r.sources),
        const Gap(),
        EmdNote(w.researchNeverAlone, tone: Tone.warn),
      ],
    );
  }

  String _sayHowSure(String sure) => switch (widget.read.strength) {
    null => sure,
    final s => context.words.researchSaySure(sure, s.index + 1, EvidenceStrength.values.length),
  };

  String _checked(BuildContext context, ResearchItem r) =>
      [r.checkedBy!, if (r.checkedOn case final day?) context.say.date(day)].join(', ');
}
