import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'opening_controller.dart';

/// A branch that opens soon: what the template did by itself, and what still needs a person.
class ChNewScreen extends ConsumerStatefulWidget {
  const ChNewScreen({super.key});

  @override
  ConsumerState<ChNewScreen> createState() => _ChNewScreenState();
}

class _ChNewScreenState extends ConsumerState<ChNewScreen> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.chainNew,
      value: ref.watch(openingProvider),
      retry: () => ref.invalidate(openingProvider),
      panes: (context, o) {
        if (o == null) {
          return [
            Pane([EmdEmpty(w.chainNoNew, obj: Obj.shop)]),
          ];
        }
        final open = [
              for (final s in o.steps)
                if (!s.done) s,
            ],
            asked = open.every((s) => s.reminded);
        return [
          Pane([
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
            const Gap(),
            EmdStateLine(w.chainCopied(o.copied), icon: EmdIcons.check2All, tone: Tone.act),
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
                  onPressed: busy || asked ? null : () => attempt(ref.read(openingProvider.notifier).remind),
                ),
            ],
          ),
        ];
      },
    );
  }
}
