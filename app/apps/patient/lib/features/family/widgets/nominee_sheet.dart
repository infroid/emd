import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../family_controller.dart';

/// What being a nominee means while no hospital asks. For a lawyer to confirm.
class NomineeSheet extends StatelessWidget {
  const NomineeSheet(this.role, {super.key});
  final NomineeRole role;

  @override
  Widget build(BuildContext context) {
    final w = context.words, name = role.patientName, first = firstName(name);
    return EmdSheet(
      title: w.familyNamedYou(first),
      sub: w.familyNoRequest,
      foot: [EmdButton.secondary(w.close, onPressed: context.closeSheet<void>)],
      children: [
        EmdWay(
          at: 0,
          ride: Obj.records,
          from: WayEnd(first, initials: initialsOf(name), pic: pictureOf(name)),
          to: WayEnd(w.familyChecked, pic: Obj.hospital),
          label: w.familySayWouldGo(first),
        ),
        const Gap(),
        EmdPoints([
          (EmdIcons.heartPulse, w.familyOnlyIf(first)),
          (EmdIcons.check2Circle, w.familyYouApprove),
          (EmdIcons.eyeSlash, w.familyNeverSee),
        ]),
      ],
    );
  }
}
