import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'body_mark.dart';
import 'body_motion.dart';
import 'body_part.dart';
import 'body_place.dart';
import 'still_places.dart';

/// Where a place in the body stands on a page of this [size], seen from the front: the same reckoning as in BodyScene.
class _Frame {
  _Frame(BodyFigure figure, BodyLayer layer, this.size) {
    final (at, half, wide) = BodyMotion.frame(figure, layer);
    middle = at;
    perPoint = 2 * math.max(half, wide * size.height / size.width) / size.height;
  }
  final Size size;
  late final double middle, perPoint;

  Rect room(StillRoom r) => Rect.fromLTRB(
    size.width / 2 + r.left / perPoint,
    size.height / 2 - (r.top - middle) / perPoint,
    size.width / 2 + r.right / perPoint,
    size.height / 2 - (r.bottom - middle) / perPoint,
  );
}

/// The marks on the still picture.
Map<BodyPlace, (Rect, Offset)> stillSpots(BodyFigure figure, BodyLayer layer, List<BodyMark> marks, Size size) {
  if (size.isEmpty) return const {};
  final frame = _Frame(figure, layer, size), known = stillPlaces[figure]!;
  return {
    for (final mark in marks)
      if (known[mark.place] case final room?) mark.place: (frame.room(room), mark.at.withinRect(frame.room(room))),
  };
}

/// The still picture of a view, just where the living body will stand.
class BodyStill extends StatelessWidget {
  const BodyStill(this.figure, this.layer, this.size, {super.key});
  final BodyFigure figure;
  final BodyLayer layer;
  final Size size;

  @override
  Widget build(BuildContext context) {
    if (size.isEmpty) return const SizedBox();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: _Frame(figure, layer, size).room(stillArea(figure, layer)),
          child: Image.asset(
            'assets/stills/${figure.letter}_${layer.name}.webp',
            package: 'emd_body3d',
            fit: BoxFit.fill,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }
}
