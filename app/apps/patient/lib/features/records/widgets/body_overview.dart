import 'package:emd_body3d/emd_body3d.dart' hide BodyPart;
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/body_health.dart';
import '../../../shared/body_places.dart';
import 'body_words.dart';
import 'piece_words.dart';

/// Below the whole body: the part to look at first, then the others with something to ask about.
class BodyOverview extends StatelessWidget {
  const BodyOverview(this.parts, {super.key, required this.view, required this.onPart, required this.onAll});
  final List<BodyPart> parts;
  final BodyLayer view;
  final ValueChanged<BodyPartId> onPart;
  final ValueChanged<List<BodyPart>> onAll;

  @override
  Widget build(BuildContext context) {
    final w = context.words, first = parts.firstIn(view);
    final watched = [...parts.watched.where((p) => p != first)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(liveRegion: true, child: EmdSlab(children: [_row(context, first)])),
        EmdSection(
          switch (parts.scored) {
            _ when watched.isNotEmpty && first.watched => parts.scored ? w.recordsAlsoWatch : w.recordsAlsoAsk,
            true => watched.isEmpty ? w.recordsNothingElse : w.recordsWatchList,
            false => watched.isEmpty ? w.recordsAllParts : w.recordsAskList,
          },
          action: w.recordsAllOf('${parts.length}'),
          onAction: () => onAll(parts),
        ),
        if (watched.isNotEmpty) EmdRings([for (final p in watched) context.partRing(p, onPressed: () => onPart(p.id))]),
        const Gap(),
        Words.small(parts.scored ? w.recordsScoresNote : w.recordsValuesNote, center: true),
      ],
    );
  }

  Widget _row(BuildContext context, BodyPart p) => EmdRow(
    context.partName(p),
    lead: EmdMiniDial(
      obj: bodyPartObj(p.id),
      fill: context.ringOf(p),
      flat: p.score == null,
      tone: p.watched ? RingPart.watch : RingPart.done,
      size: 64,
    ),
    sub: context.partScore(p),
    under: [Words.small(context.partState(p), tone: p.watched ? Tone.warn : Tone.muted)],
    say: context.sayPart(p),
    onPressed: () => onPart(p.id),
  );
}

/// The seven ways to see the body. An amber dot stands on those with something to ask a doctor about.
class BodyViews extends StatelessWidget {
  const BodyViews(this.motion, this.parts, {super.key, required this.figure});
  final BodyMotion motion;
  final List<BodyPart> parts;
  final BodyFigure figure;

  @override
  Widget build(BuildContext context) {
    final w = context.words, toAsk = {for (final p in parts.watched) bodyPlaces[p.id]?.layer};
    return EmdViews(
      [
        for (final view in BodyLayer.values)
          ViewItem(
            context.viewName(view),
            picture: BodyStage.keyPicture(figure, view),
            watch: toAsk.contains(view),
            say: toAsk.contains(view) ? w.recordsViewAsk(context.viewName(view)) : null,
          ),
      ],
      chosen: motion.layer.index,
      onChosen: (i) => motion.see(BodyLayer.values[i]),
      label: w.recordsViews,
    );
  }
}
