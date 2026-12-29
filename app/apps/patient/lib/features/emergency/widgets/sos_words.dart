import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../sos_run.dart';

/// How an open SOS is said. Every sentence claims only what the service itself answered.
extension SosWords on BuildContext {
  /// A small phone with large letters. There, what is not confirmed and the way to 112 go first, before any picture.
  bool get tight => MediaQuery.sizeOf(this).height < 700 && MediaQuery.textScalerOf(this).scale(10) > 11;

  /// What to know and what to do now. Without a position it also says to tell 112 where one is, because nothing else does.
  String textOf(SosNow now, {required bool backOnline}) {
    final w = words, phase = now.phase, where = now.located ? 'known' : 'unknown';
    if (phase == SosPhase.over) return w.emergencyPhaseSub('over');
    if (phase == SosPhase.answered) {
      final said = now.crew == null ? w.emergencyPhaseSub('answered') : w.emergencyTheirEstimate;
      return now.located ? said : '$said ${w.emergencyTheyLackIt}';
    }
    if (backOnline) return '${w.emergencyBackOnline} ${w.emergencyTryOrCall(where)}';
    final said = w.emergencyPhaseSub(phase.name);
    return phase.failed ? '$said ${w.emergencyJustCall(where)}' : '$said ${w.emergencyDoNotWait(where)}';
  }
}
