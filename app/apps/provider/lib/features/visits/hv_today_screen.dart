import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'visits_controller.dart';
import 'widgets/visit_words.dart';

/// The homes of today: whose door is next, and one button that moves the visit on.
class HvTodayScreen extends ConsumerWidget {
  const HvTodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, desk = homeDayProvider(context.carer), all = ref.watch(desk);
    return CarePage(
      w.visitsToday,
      root: true,
      sub: context.say.date(context.say.now.indiaDay, weekday: true),
      value: all,
      retry: () => ref.invalidate(desk),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([
              EmdEmpty(
                w.visitsNone,
                obj: Obj.home,
                action: context.onOwn ? w.visitsSeeAsks : null,
                onAction: () => context.goTo('hvAsk'),
              ),
            ]),
          ];
        }
        final open = [...all.where((v) => !v.isDone)], done = [...all.where((v) => v.isDone)];
        // a visit that has begun stays on top, also when an earlier one comes in
        open.sort((a, b) => b.step.index.compareTo(a.step.index));
        return [
          Pane([
            if (open.isEmpty)
              EmdMoment(w.visitsAllDone, obj: Obj.home, words: w.visitsSeen(done.length))
            else
              _NextHome(open.first, done: done.length, all: all.length),
          ]),
          Pane([
            if (open.length > 1) ...[
              EmdSection(w.visitsAfterThat),
              EmdSlab(children: [for (final v in open.skip(1)) _row(context, v)]),
            ],
            if (done.isNotEmpty) ...[
              EmdSection(w.visitsDone),
              EmdSlab(children: [for (final v in done) _row(context, v)]),
            ],
          ]),
        ];
      },
    );
  }

  Widget _row(BuildContext context, HomeVisit v) => EmdRow(
    v.name,
    lead: PatientFace(v.name),
    sub: v.missed == null ? v.area : context.words.visitsMiss(v.missed!),
    subTone: v.missed == null ? Tone.muted : Tone.warn,
    when: v.isDone ? null : context.say.clock(v.at),
    end: v.isDone && v.missed == null ? const EmdTick(on: true) : null,
    onPressed: () => context.open('hvVisit', {'id': v.id}),
  );
}

class _NextHome extends ConsumerStatefulWidget {
  const _NextHome(this.visit, {required this.done, required this.all});
  final HomeVisit visit;
  final int done, all;

  @override
  ConsumerState<_NextHome> createState() => _NextHomeState();
}

class _NextHomeState extends ConsumerState<_NextHome> with Busy {
  Future<void> _go() async {
    final v = widget.visit, day = ref.read(homeDayProvider(context.carer).notifier);
    if (v.step != HomeStep.there && !await attempt(() => day.goOn(v.id)) || !mounted) return;
    context.open('hvVisit', {'id': v.id});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, v = widget.visit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: EmdDial.parts(
            [for (var i = 0; i < widget.all; i++) i < widget.done ? RingPart.done : RingPart.todo],
            size: 212,
            label: w.visitsDialSay(v.name, widget.done, widget.all),
            onPressed: () => context.open('hvVisit', {'id': v.id}),
            children: [PatientFace.large(v.name)],
          ),
        ),
        const Gap(),
        Words.title(v.name, center: true),
        Words('${context.say.clock(v.at)}, ${v.why}', tone: Tone.muted, center: true),
        Words.small('${v.area}, ${context.kilometres(v.km)}', center: true),
        const Gap(),
        EmdButton(
          v.step == HomeStep.there ? w.visitsOpen : w.visitsStep(v.step.name),
          icon: v.step == HomeStep.planned ? EmdIcons.scooter : null,
          wide: true,
          onPressed: busy ? null : _go,
        ),
      ],
    );
  }
}
