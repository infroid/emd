import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../body_controller.dart';

/// How a part of the body is named and drawn on the map, in the list and on its own page.
extension BodyWords on BuildContext {
  String partName(BodyPart p) => words.bodyPart(p.id.name);

  /// "71 of 100".
  String partScore(BodyPart p) => '${say.number(p.score)} ${words.recordsOf100}';

  /// Never praise: the score is no diagnosis. A clinician has to confirm these words.
  String partState(BodyPart p) {
    if (p.watched) return words.recordsWatch;
    return p.toAsk.isEmpty ? words.recordsNothingFound : askAbout(p);
  }

  /// "Ask a doctor about Triglycerides." Only for a part with something in `toAsk`.
  String askAbout(BodyPart p) => words.recordsAskAbout([for (final v in p.toAsk) v.name].reduce(words.recordsAnd));

  String sayPart(BodyPart p) => words.recordsSayPart(partName(p), say.number(p.score), partState(p));

  RingItem partRing(BodyPart p, {required VoidCallback onPressed}) => RingItem(
    partName(p),
    under: partScore(p),
    obj: bodyPartObj(p.id),
    fill: RingShare(p.score / 100),
    tone: p.watched ? RingPart.watch : RingPart.done,
    say: sayPart(p),
    onPressed: onPressed,
  );
}
