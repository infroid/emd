import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/ward.dart';
import 'care_controller.dart';

/// The end of a shift. Only what changed since the last handover, made from the chart, so that nothing has to be written again. It is over when
/// the next nurse has read it and takes the beds.
class NuHandoverScreen extends ConsumerStatefulWidget {
  const NuHandoverScreen({super.key});

  @override
  ConsumerState<NuHandoverScreen> createState() => _NuHandoverScreenState();
}

class _NuHandoverScreenState extends ConsumerState<NuHandoverScreen> with Busy {
  HandoverKeeper get _keep => ref.read(handoverProvider.notifier);

  Future<void> _addNote(String before) async {
    var text = before;
    final note = await context.sheet<String>(
      (context) => EmdSheet(
        title: context.words.nurseNote,
        foot: [EmdButton(context.words.save, onPressed: () => context.closeSheet(text))],
        children: [
          EmdField(
            context.words.nurseNote,
            nameHidden: true,
            start: before,
            lines: 3,
            capitals: TextCapitalization.sentences,
            onChanged: (t) => text = t,
          ),
        ],
      ),
    );
    if (note != null && mounted) await attempt(() => _keep.write(note.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, beds = ref.watch(myWardProvider).value ?? const <WardBed>[];
    final tasks = ref.watch(tasksProvider).value ?? const <WardTask>[];
    final next = HandoverKeeper.next.split(' ').first;
    return CarePage(
      w.nurseHandover,
      root: true,
      value: ref.watch(handoverProvider),
      retry: () => ref.invalidate(handoverProvider),
      panes: (context, h) {
        final mine = beds.where((b) => b.mine && b.isUsed).length;
        if (h.step != HandoverStep.writing) return [_given(context, h, mine)];
        if (beds.isEmpty) {
          return [
            Pane([EmdEmpty(w.nurseNoBeds, obj: Obj.bed)]),
          ];
        }
        final watched = handoverNews.where((n) => n.$2).length, changed = handoverNews.length - watched;
        return [
          Pane(
            [
              EmdDayBar([
                for (var i = 0; i < watched; i++) BarPart.bad,
                for (var i = 0; i < changed; i++) BarPart.now,
                for (var i = handoverNews.length; i < mine; i++) BarPart.later,
              ], label: w.nurseHandoverSay(watched, changed, mine - handoverNews.length)),
              const Gap(),
              const HandoverNews(),
              const Gap(),
              if (h.note.isNotEmpty) EmdNote(h.note, icon: EmdIcons.pencil),
              EmdButton.quiet(w.nurseAddNote, icon: EmdIcons.pencil, onPressed: busy ? null : () => _addNote(h.note)),
            ],
            foot: [EmdButton(w.nurseGiveTo(next), wide: true, onPressed: busy ? null : () => attempt(_keep.give))],
          ),
          Pane([EmdSection(w.nurseLeftForYou, first: context.wide), LeftTasks(tasks)]),
        ];
      },
    );
  }

  /// It waits for the next nurse, or they have taken the beds.
  Pane _given(BuildContext context, Handover h, int beds) {
    final w = context.words, next = HandoverKeeper.next, first = next.split(' ').first;
    if (h.step == HandoverStep.taken) {
      return Pane([
        EmdMoment(
          w.nurseHandedOver,
          obj: Obj.clipboard,
          words: w.nurseTookAt(next, beds, context.say.time(h.takenAt!)),
        ),
      ]);
    }
    return Pane([
      EmdMoment(w.nurseWaitsFor(first), obj: Obj.clipboard, words: w.nurseYoursStill),
      const Gap(),
      EmdButton(w.nurseReadsIt(first), wide: true, onPressed: () => context.open('nuAccept')),
      const Gap(),
      EmdButton.quiet(w.undo, onPressed: busy ? null : () => attempt(_keep.undo)),
    ]);
  }
}

/// What is new at the beds since the last handover.
class HandoverNews extends StatelessWidget {
  const HandoverNews({super.key, this.read, this.onRead});

  /// Which beds the next nurse has read. Null: this is the page of the one who leaves.
  final Set<String>? read;
  final ValueChanged<String>? onRead;

  @override
  Widget build(BuildContext context) => EmdSlab(
    children: [
      for (final (bed, watch, what) in handoverNews)
        EmdRow(
          what,
          lead: EmdAvatar(bed),
          sub: watch ? context.words.nurseWatch : null,
          subTone: Tone.bad,
          picked: read?.contains(bed),
          many: read != null,
          onPressed: () => onRead == null ? context.open('nuBed', {'id': bed}) : onRead!(bed),
        ),
    ],
  );
}

class LeftTasks extends StatelessWidget {
  const LeftTasks(this.tasks, {super.key});
  final List<WardTask> tasks;

  @override
  Widget build(BuildContext context) => EmdSlab(
    children: [
      for (final t in [...tasks.where((t) => !t.done)]..sort((a, b) => a.at.compareTo(b.at)))
        EmdRow(
          t.what,
          lead: EmdAvatar(t.bed),
          value: context.say.clock(t.at),
          valueTone: t.late ? Tone.warn : Tone.plain,
        ),
    ],
  );
}
