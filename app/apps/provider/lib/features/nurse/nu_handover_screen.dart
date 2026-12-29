import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/ward.dart';
import 'care_controller.dart';

/// The end of a shift. Only what changed since the last handover, made from the chart, so that nothing has to be written again.
class NuHandoverScreen extends ConsumerStatefulWidget {
  const NuHandoverScreen({super.key});

  @override
  ConsumerState<NuHandoverScreen> createState() => _NuHandoverScreenState();
}

class _NuHandoverScreenState extends ConsumerState<NuHandoverScreen> {
  static const _changed = [
    ('307', 'watch', 'Oxygen 91%, 2 litres'),
    ('310', 'changed', 'Theatre at 2:30 PM'),
    ('306', 'changed', 'Two doses held'),
    ('309', 'changed', 'Goes home at 3:00 PM'),
  ];
  String _note = '';
  bool _done = false;

  Future<void> _addNote() async {
    var text = _note;
    final note = await context.sheet<String>(
      (context) => EmdSheet(
        title: context.words.nurseNote,
        foot: [EmdButton(context.words.save, onPressed: () => context.closeSheet(text))],
        children: [
          EmdField(
            context.words.nurseNote,
            nameHidden: true,
            start: _note,
            lines: 3,
            capitals: TextCapitalization.sentences,
            onChanged: (t) => text = t,
          ),
        ],
      ),
    );
    if (note != null) setState(() => _note = note.trim());
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, beds = ref.watch(wardProvider).value ?? const <WardBed>[];
    return CarePage(
      w.nurseHandover,
      root: true,
      value: ref.watch(tasksProvider),
      retry: () => ref.invalidate(tasksProvider),
      panes: (context, tasks) {
        final mine = beds.where((b) => b.mine).length,
            left = tasks.where((t) => !t.done).toList()..sort((a, b) => a.at.compareTo(b.at));
        if (_done) {
          return [
            Pane([
              EmdMoment(w.nurseHandedOver, obj: Obj.clipboard, words: w.nurseHandedWhat),
              const Gap(),
              EmdButton.secondary(w.undo, wide: true, onPressed: () => setState(() => _done = false)),
            ]),
          ];
        }
        if (beds.isEmpty) {
          return [
            Pane([EmdEmpty(w.nurseNoBeds, obj: Obj.bed)]),
          ];
        }
        return [
          Pane(
            [
              EmdDayBar([
                BarPart.bad,
                for (var i = 1; i < _changed.length; i++) BarPart.now,
                for (var i = _changed.length; i < mine; i++) BarPart.later,
              ], label: w.nurseHandoverSay(1, _changed.length - 1, mine - _changed.length)),
              const Gap(),
              EmdSlab(
                children: [
                  for (final (bed, how, what) in _changed)
                    EmdRow(
                      what,
                      lead: EmdAvatar(bed),
                      sub: how == 'watch' ? w.nurseWatch : null,
                      subTone: Tone.bad,
                      onPressed: () => context.open('nuBed', {'id': bed}),
                    ),
                ],
              ),
              const Gap(),
              if (_note.isNotEmpty) EmdNote(_note, icon: EmdIcons.pencil),
              EmdButton.quiet(w.nurseAddNote, icon: EmdIcons.pencil, onPressed: _addNote),
            ],
            foot: [EmdButton(w.nurseTakesOver('Rita'), wide: true, onPressed: () => setState(() => _done = true))],
          ),
          Pane([
            EmdSection(w.nurseLeftForYou, first: context.wide),
            EmdSlab(
              children: [
                for (final t in left)
                  EmdRow(
                    t.what,
                    lead: EmdAvatar(t.bed),
                    value: context.say.clock(t.at),
                    valueTone: t.late ? Tone.warn : Tone.plain,
                  ),
              ],
            ),
          ]),
        ];
      },
    );
  }
}
