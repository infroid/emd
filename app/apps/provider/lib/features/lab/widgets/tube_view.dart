import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../lab_controller.dart';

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

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = ref.watch(tubesProvider).requireValue.where((t) => t.id == widget.id).firstOrNull;
    if (t == null) return const SizedBox();
    if (t.trouble != null) {
      return EmdButton(w.labAgain, wide: true, onPressed: busy ? null : () => context.toast(w.labAgainAsked));
    }
    return switch (t.stage) {
      TubeStage.collected => EmdButton.secondary(
        w.labReceive,
        wide: true,
        onPressed: busy ? null : () => _move(TubeStage.received, w.labStage('received')),
      ),
      TubeStage.received => EmdButton.secondary(
        w.labStart,
        wide: true,
        onPressed: busy ? null : () => _move(TubeStage.running, w.labStage('running')),
      ),
      TubeStage.running => EmdButton.secondary(
        w.labEnter,
        wide: true,
        onPressed: t.values.isEmpty ? null : () => context.open('lbEnter', {'id': t.id}),
      ),
      TubeStage.checked => EmdButton.secondary(w.labWaitsSign, wide: true, onPressed: null),
      TubeStage.released => EmdButton.secondary(
        w.labPrintReport,
        icon: EmdIcons.printer,
        wide: true,
        onPressed: () => context.toast(w.printing),
      ),
    };
  }
}
