import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/role.dart';
import '../lab_controller.dart';
import '../machines_controller.dart';
import 'value_list.dart';
import 'value_sheets.dart';

/// One tube: whose it is, and where it was when.
class TubeView extends ConsumerWidget {
  const TubeView(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, t = ref.watch(tubesProvider).requireValue.where((t) => t.id == id).firstOrNull;
    if (t == null) return EmdEmpty(w.labNoTube, obj: Obj.lab);
    final at = t.stage.index;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: EmdObject(Obj.vial, size: 92)),
        const Gap(),
        Words.title(t.name, center: true),
        Words.small('${t.tests}, ${t.age}, ${w.sex(t.sex)}', center: true),
        if (t.trouble != null) ...[
          const Gap(),
          EmdNote(w.labTroubleWhat, title: w.labTrouble(t.trouble!), tone: Tone.bad),
        ],
        if (t.stage == TubeStage.released && t.hasResult) ...[const Gap(), ValueList(t)],
        const Gap(),
        EmdSlab.pad(
          children: [
            EmdTimeline([
              for (final s in TubeStage.values)
                Stop(
                  w.labStage(s.name),
                  sub: s.index > at
                      ? null
                      : [
                          context.say.clock(700 + s.index * 21),
                          if (s.index == at) ?t.where,
                          if (s == TubeStage.checked) ?t.by,
                        ].join(', '),
                  state: s.index < at
                      ? StopState.done
                      : s.index == at
                      ? StopState.now
                      : StopState.todo,
                ),
            ]),
          ],
        ),
      ],
    );
  }
}

/// The one next step of a tube. A spoiled tube is collected again, and the ward hears it.
class TubeActs extends ConsumerStatefulWidget {
  const TubeActs(this.id, {super.key});
  final String id;

  @override
  ConsumerState<TubeActs> createState() => _TubeActsState();
}

class _TubeActsState extends ConsumerState<TubeActs> with Busy {
  Future<void> _move(TubeStage to, String said) async {
    if (await attempt(() => ref.read(tubesProvider.notifier).move(widget.id, to)) && mounted) context.toast(said);
  }

  Future<void> _again() async {
    if (await attempt(() => ref.read(tubesProvider.notifier).again(widget.id)) && mounted) {
      context.toast(context.words.labAgainAsked);
    }
  }

  /// Only a machine that does this test and whose control passed today takes a patient's tube.
  Future<void> _start(Tube t) async {
    final w = context.words;
    final can = [...?ref.read(machinesProvider).value?.where((m) => m.does.contains(t.tests))];
    final ready = [
      for (final m in can)
        if (m.mayRun) m.name,
    ];
    if (ready.isEmpty) {
      final why = can.isEmpty ? w.labNoneDoes(t.tests) : w.labControlFirst(can.first.name);
      return context.toast(why, kind: ToastKind.news);
    }
    final on = ready.length == 1 ? ready.single : await context.askOne(w.labWhichMachine, ready, say: (m) => m);
    if (on == null || !mounted) return;
    final keep = ref.read(tubesProvider.notifier);
    if (await attempt(() => keep.move(widget.id, TubeStage.running, where: on)) && mounted) context.toast(on);
  }

  @override
  Widget build(BuildContext context) {
    // loaded beforehand, so that the question for the machine comes at once
    ref.watch(machinesProvider);
    final w = context.words, t = ref.watch(tubesProvider).requireValue.where((t) => t.id == widget.id).firstOrNull;
    if (t == null) return const SizedBox();
    if (t.trouble != null) {
      return EmdButton(w.labAgain, wide: true, onPressed: busy ? null : _again);
    }
    return switch (t.stage) {
      TubeStage.collected => EmdButton.secondary(
        w.labReceive,
        wide: true,
        onPressed: busy ? null : () => _move(TubeStage.received, w.labStage('received')),
      ),
      TubeStage.received => EmdButton.secondary(w.labStart, wide: true, onPressed: busy ? null : () => _start(t)),
      TubeStage.running => EmdButton.secondary(
        t.values.isEmpty ? w.labType : w.labEnter,
        wide: true,
        onPressed: () => context.open('lbEnter', {'id': t.id}),
      ),
      TubeStage.checked => EmdButton.secondary(w.labWaitsSign, wide: true, onPressed: null),
      TubeStage.released => EmdButtons([
        if (RoleScope.of(context) == StaffRole.pathologist && t.values.isNotEmpty)
          EmdButton.quiet(w.labCorrect, onPressed: () => context.sheet<void>((_) => CorrectSheet(t))),
        EmdButton.secondary(
          w.labPrintReport,
          icon: EmdIcons.printer,
          wide: true,
          onPressed: () => context.toast(w.printing),
        ),
      ]),
    };
  }
}
