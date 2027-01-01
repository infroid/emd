import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'opening_controller.dart';
import 'widgets/start_branch_sheet.dart';

/// A branch that opens soon: what the template did by itself, and what still needs a person.
class ChNewScreen extends ConsumerStatefulWidget {
  const ChNewScreen({super.key});

  @override
  ConsumerState<ChNewScreen> createState() => _ChNewScreenState();
}

class _ChNewScreenState extends ConsumerState<ChNewScreen> with Busy {
  String? _name;

  Future<void> _start() async {
    final name = await context.sheet<String>((_) => const StartBranchSheet());
    if (name != null && mounted) setState(() => _name = name);
  }

  /// What only a person can do is ticked by a person.
  Future<void> _done(Opening o, OpenStep s) async {
    final w = context.words;
    final yes = await context.askOne(
      w.chainStep(s.kind.name),
      const [true],
      say: (_) => w.chainStepDone,
      sub: (_) => s.who,
    );
    if (yes == null || !mounted) return;
    await attempt(() => ref.read(openingProvider.notifier).tick(o.name, s.kind));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.chainNew,
      value: ref.watch(openingProvider),
      retry: () => ref.invalidate(openingProvider),
      acts: [Act(w.chainStart, EmdIcons.plusLg, _start)],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.chainNoNew, obj: Obj.shop, action: w.chainStart, onAction: _start)]),
          ];
        }
        final o = all.where((o) => o.name == _name).firstOrNull ?? all.first;
        final open = [
              for (final s in o.steps)
                if (!s.done) s,
            ],
            asked = open.every((s) => s.reminded);
        return [
          Pane([
            if (all.length > 1) ...[
              EmdPills<String>(
                label: w.chainNew,
                options: [for (final o in all) (o.name, o.name)],
                chosen: {o.name},
                slide: true,
                onChanged: (name) => setState(() => _name = name),
              ),
              const Gap(),
            ],
            Center(
              child: EmdDial.share(
                o.done / o.all,
                size: 184,
                label: w.chainDone(o.done, o.all),
                children: [DiscNumber('${o.done}'), DiscSmall(w.chainOf(o.all))],
              ),
            ),
            const Gap(),
            Words.title(o.name, center: true),
            Words.small(w.chainOpensIn(o.days), center: true),
            if (o.copied > 0) ...[
              const Gap(),
              EmdStateLine(w.chainCopied(o.copied, o.like), icon: EmdIcons.check2All, tone: Tone.act),
            ],
          ], flex: 2),
          Pane(
            [
              if (open.isEmpty)
                EmdEmpty(w.chainCanOpen, obj: Obj.tick)
              else
                EmdSlab(
                  children: [
                    for (final s in open)
                      EmdRow(
                        w.chainStep(s.kind.name),
                        sub: s.reminded ? w.chainReminded : s.who,
                        subTone: s.reminded ? Tone.act : Tone.muted,
                        value: s.blocks ? w.chainMust : null,
                        valueTone: Tone.warn,
                        onPressed: busy ? null : () => _done(o, s),
                      ),
                  ],
                ),
              if (context.wide) ...[
                EmdSection(w.done),
                EmdSlab(
                  children: [
                    for (final s in o.steps)
                      if (s.done) EmdRow(w.chainStep(s.kind.name), end: const EmdTick(on: true)),
                  ],
                ),
              ],
            ],
            flex: 3,
            foot: [
              if (open.isNotEmpty)
                EmdButton(
                  asked ? w.chainReminded : w.chainRemind({for (final s in open) s.who}.length),
                  wide: true,
                  onPressed: busy || asked
                      ? null
                      : () => attempt(() => ref.read(openingProvider.notifier).remind(o.name)),
                ),
            ],
          ),
        ];
      },
    );
  }
}
