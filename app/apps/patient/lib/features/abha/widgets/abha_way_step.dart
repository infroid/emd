import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../abha_controller.dart';
import 'abha_step.dart';

const wayObjects = {
  AbhaCheckMethod.aadhaar: Obj.fingerprint,
  AbhaCheckMethod.mobile: Obj.mobile,
  AbhaCheckMethod.drivingLicence: Obj.licence,
  AbhaCheckMethod.pan: Obj.pan,
};

/// What the person proves themselves with.
class AbhaWayStep extends ConsumerWidget {
  const AbhaWayStep(this.arrival, {super.key, required this.languageKey});
  final AbhaArrival arrival;
  final Widget languageKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, form = ref.read(abhaForm(arrival.linksOnly).notifier);
    return AbhaStepPage(
      arrival,
      languageKey: languageKey,
      foot: EmdFoot(
        children: [EmdButton.secondary(w.abhaHaveOne, onPressed: () => form.choose(AbhaCheckMethod.abhaNumber))],
      ),
      children: [
        EmdMoment(w.abhaHow, obj: Obj.idcard, words: w.abhaIsFree, small: true),
        const Gap(),
        EmdKeys.big([
          for (final MapEntry(key: way, value: obj) in wayObjects.entries)
            KeyItem(w.abhaProof(way.name), obj: obj, say: w.abhaWaySay(way.name), onPressed: () => form.choose(way)),
        ], columns: 2),
      ],
    );
  }
}
