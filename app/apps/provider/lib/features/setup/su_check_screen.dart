import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';

/// Where the look into the register of doctors stands, and what works in the meantime.
class SuCheckScreen extends StatelessWidget {
  const SuCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = context.say.now;
    String ago(int minutes) => context.say.time(now.subtract(Duration(minutes: minutes)));
    return EmdPage(
      head: EmdHead(w.setupChecking, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton.secondary(
            w.setupCallEmd,
            icon: EmdIcons.telephone,
            onPressed: () => context.toast(w.setupCallPretend, kind: ToastKind.news),
          ),
        ],
      ),
      children: [
        const Center(child: EmdObject(Obj.shield, size: 92)),
        const Gap(),
        EmdSlab.pad(
          children: [
            EmdTimeline([
              Stop(w.setupSent, sub: ago(31)),
              Stop(w.setupFound, sub: ago(4)),
              Stop(w.setupMatches, sub: ago(4)),
              Stop(w.setupPerson, sub: w.setupPersonWhen, state: StopState.now),
              Stop(w.setupMaySign, state: StopState.todo),
            ]),
          ],
        ),
        EmdSection(w.setupMeanwhile),
        EmdSigns([
          SignItem(w.setupQueue, obj: Obj.people, tone: Tone.act),
          SignItem(w.setupDrafts, obj: Obj.report, tone: Tone.act),
          SignItem(w.setupSigning, obj: Obj.sign, tone: Tone.warn),
        ]),
      ],
    );
  }
}
