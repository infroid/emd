import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/cared_person.dart';

/// Home of somebody who takes no medicines and looks after another one: that day comes first. Adding a medicine of their own stays one
/// press away.
class CaredFirst extends ConsumerWidget {
  const CaredFirst(this.people, {super.key});
  final List<CaredPerson> people;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = people.first, state = context.stateOf(first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CaredDial(first, now: ref.watch(nowProvider), size: 248, onPressed: () => context.openCared(first)),
        const Gap(),
        Words.title(first.name, center: true),
        if (state.tone != Tone.muted) Words(state.text, tone: state.tone, center: true),
        const Gap.slab(),
        EmdSlab(
          children: [
            for (final p in people.skip(1)) CaredRow(p),
            EmdRow(context.words.homeAddMedicine, obj: Obj.pillbottle, onPressed: () => context.open('rxNew')),
          ],
        ),
        const Gap.group(),
      ],
    );
  }
}
