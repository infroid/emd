import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/body_health.dart';

/// How a part of the body is named and drawn on the map, in the list and on its own page.
extension BodyWords on BuildContext {
  String partName(BodyPart p) => words.bodyPart(p.id.name);

  /// "71 of 100". Null while no clinician has approved how a score is worked out.
  String? partScore(BodyPart p) => p.score == null ? null : '${say.number(p.score!)} ${words.recordsOf100}';

  /// Never praise: the score is no diagnosis. A clinician has to confirm these words.
  String partState(BodyPart p) {
    if (p.score != null && p.watched) return words.recordsWatch;
    if (p.toAsk.isNotEmpty) return askAbout(p);
    return p.score == null ? words.recordsValues(p.values.length) : words.recordsNothingFound;
  }

  /// "Ask a doctor about Triglycerides." Only for a part with something in `toAsk`.
  String askAbout(BodyPart p) => words.recordsAskAbout([for (final v in p.toAsk) v.name].reduce(words.recordsAnd));

  String sayPart(BodyPart p) => p.score == null
      ? '${partName(p)}, ${partState(p)}'
      : words.recordsSayPart(partName(p), say.number(p.score!), partState(p));

  /// The ring of a score. Without one there is nothing to draw.
  RingFill? ringOf(BodyPart p) => p.score == null ? null : RingShare(p.score! / 100);

  RingItem partRing(BodyPart p, {required VoidCallback onPressed}) => RingItem(
    partName(p),
    under: partScore(p),
    obj: bodyPartObj(p.id),
    fill: ringOf(p),
    tone: p.watched ? RingPart.watch : RingPart.done,
    say: sayPart(p),
    onPressed: onPressed,
  );
}
