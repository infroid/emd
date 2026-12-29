import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medical_id.dart';

/// The blood group, large enough to read from a distance.
class BloodDial extends StatelessWidget {
  const BloodDial(this.group, {super.key, this.size = 184});
  final BloodGroup? group;
  final double size;

  @override
  Widget build(BuildContext context) {
    final w = context.words, sign = group?.sign;
    return EmdDial.share(
      0,
      size: size,
      label: sign == null ? w.emergencyNoBlood : w.emergencySayBlood(sign),
      children: [
        const EmdObject(Obj.blood, size: 36),
        if (sign == null) DiscSmall(w.notRecorded) else DiscNumber(sign),
      ],
    );
  }
}
