import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';

/// Two questions of their own, apart from sharing records. A switch moves only when the server has said yes.
class ConsentSwitches extends ConsumerStatefulWidget {
  const ConsentSwitches(this.visitId, this.followUp, {super.key});
  final String visitId;
  final FollowUpConsent followUp;

  @override
  ConsumerState<ConsentSwitches> createState() => _ConsentSwitchesState();
}

class _ConsentSwitchesState extends ConsumerState<ConsentSwitches> with Busy {
  void _followUp(bool on) => attempt(() => ref.read(myVisitsRepository).setFollowUp(widget.visitId, agreed: on));

  void _research(PrivacySettings old, bool on) => attempt(
    () => ref
        .read(personRepository)
        .changeSettings(
          privacy: PrivacySettings(sosLocation: old.sosLocation, usageData: old.usageData, research: on),
        ),
  );

  @override
  Widget build(BuildContext context) {
    final w = context.words, until = context.say.date(widget.followUp.until.indiaDay);
    final privacy = ref.watch(settingsProvider).value?.privacy;
    return EmdSlab(
      children: [
        EmdRow(
          w.linkPagesReminders,
          obj: Obj.bell,
          sub: w.linkPagesCheckInsUntil(until),
          end: EmdSwitch(on: widget.followUp.agreed, label: w.linkPagesSayFollowUp, onChanged: busy ? null : _followUp),
        ),
        // not known yet is not the same as off
        if (privacy != null)
          EmdRow(
            w.linkPagesImprove,
            obj: Obj.report,
            sub: w.linkPagesAnonymised,
            end: EmdSwitch(
              on: privacy.research,
              label: w.linkPagesSayImprove,
              onChanged: busy ? null : (on) => _research(privacy, on),
            ),
          ),
      ],
    );
  }
}
