import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/queue.dart';

/// The doctors with how long somebody would wait for each. One who only sees children cannot be picked for an adult.
class DoctorChoice extends StatelessWidget {
  const DoctorChoice(this.day, {super.key, required this.chosen, required this.onChanged, this.child = false});
  final DeskDay day;
  final String? chosen;
  final bool child;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSlab(
      choice: true,
      label: w.deskWhichDoctor,
      children: [
        for (final d in day.doctors)
          EmdRow(
            d.name,
            lead: EmdAvatar(initialsOf(d.name), pic: pictureOf(d.name)),
            sub: d.childrenOnly && !child ? w.deskChildrenOnly : w.deskWaitAbout(day.waitFor(d)),
            subTone: d.lateBy > 0 ? Tone.warn : Tone.muted,
            picked: d.id == chosen,
            onPressed: d.childrenOnly && !child ? null : () => onChanged(d.id),
          ),
      ],
    );
  }
}
