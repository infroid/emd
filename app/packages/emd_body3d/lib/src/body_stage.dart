import 'dart:math' as math;

import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'body_mark.dart';
import 'body_motion.dart';
import 'body_part.dart';
import 'body_place.dart';
import 'body_view.dart';
import 'still_places.dart';

/// The body on a page of an app. A still picture stands there at once, and the living one takes its place as soon as it can be drawn. On a phone
/// or in a browser that cannot draw it, the picture stays, and its marks can still be touched.
class BodyStage extends StatefulWidget {
  const BodyStage({
    required this.motion,
    required this.figure,
    required this.label,
    this.marks = const [],
    this.instead,
    this.onPart,
    super.key,
  });
  final BodyMotion motion;
  final BodyFigure figure;

  /// What a screen reader calls the picture.
  final String label;
  final List<BodyMark> marks;

  /// What stands for a part that is out while there is only the still picture.
  final Widget? instead;

  /// A part was touched, or the page beside it (null).
  final ValueChanged<BodyPart?>? onPart;

  /// The picture of a view on its key.
  static ImageProvider keyPicture(BodyFigure figure, BodyLayer view) =>
      AssetImage('assets/views/${figure.letter}_${view.name}.webp', package: 'emd_body3d');

  @override
  State<BodyStage> createState() => _BodyStageState();
}

class _BodyStageState extends State<BodyStage> {
  final _spots = ValueNotifier(const BodySpots({}, 0));
  bool _living = false, _failed = false;
  BodyFigure? _drawn;

  /// The page this stands on comes in first, so that reading the body does not make it stumble.
  Animation<double>? _coming;
  bool _here = false;

  @override
  void initState() {
    super.initState();
    widget.motion.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_here || _coming != null) return;
    final coming = ModalRoute.of(context)?.animation;
    _here = coming == null || coming.isCompleted;
    if (!_here) _coming = coming!..addStatusListener(_arrived);
  }

  void _arrived(AnimationStatus status) {
    if (!status.isCompleted) return;
    _coming?.removeStatusListener(_arrived);
    setState(() => _here = true);
  }

  @override
  void didUpdateWidget(BodyStage old) {
    super.didUpdateWidget(old);
    if (old.figure != widget.figure) _living = false;
    if (old.motion == widget.motion) return;
    old.motion.removeListener(_changed);
    widget.motion.addListener(_changed);
  }

  @override
  void dispose() {
    widget.motion.removeListener(_changed);
    _coming?.removeStatusListener(_arrived);
    _spots.dispose();
    super.dispose();
  }

  /// Can be called while a picture is being made, so the page is built again with the next one.
  void _changed() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) return setState(() {});
    SchedulerBinding.instance.addPostFrameCallback((_) => mounted ? setState(() {}) : null);
    SchedulerBinding.instance.scheduleFrame();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.motion, away = m.asked != null || m.shown != null, still = context.still;
    const fade = Duration(milliseconds: 260);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.label,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // It goes once the living one stands before it, so that nobody sees the page between the two.
              if (!_living || _drawn != widget.figure) ...[
                AnimatedOpacity(
                  opacity: away ? 0 : 1,
                  duration: still ? Duration.zero : fade,
                  child: _Still(widget.figure, m.layer, size),
                ),
                if (away && widget.instead != null) Center(child: widget.instead),
              ],
              if (_here && !_failed)
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: BodyView(
                      motion: m,
                      figure: widget.figure,
                      marks: widget.marks,
                      spots: _spots,
                      onPart: widget.onPart,
                      onReady: (_) => setState(() => _living = true),
                      onSeen: () => setState(() => _drawn = widget.figure),
                      onFailed: (_) => setState(() => _failed = true),
                      fallback: const SizedBox.expand(),
                    ),
                  ),
                ),
              if (!away) ..._marks(size),
              const Positioned(left: 0, right: 0, bottom: 0, height: 32, child: _Fade()),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _marks(Size size) {
    final m = widget.motion, front = math.cos(m.turn.target) > .9;
    final here = [
      for (final mark in widget.marks)
        if (mark.place.layer == m.layer) mark,
    ];
    final places = stillSpots(widget.figure, m.layer, here, size);
    if (!_living) _spots.value = BodySpots(places, 1);
    final rooms = [
      for (final mark in here)
        if (places[mark.place] case (final room, final dot)?) (mark, _forFinger(room, size), dot),
    ];
    return [
      Positioned.fill(
        child: IgnorePointer(child: CustomPaint(painter: BodyDots(here, _spots, context.c))),
      ),
      // a finger touches the living part itself
      if (!_living)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: (d) => _nearest(d.localPosition, rooms)?.onPressed(),
          ),
        ),
      if (front && !m.isNear)
        for (final (mark, room, _) in rooms)
          Positioned.fromRect(
            key: ValueKey(mark.place),
            rect: room,
            child: Semantics(button: true, label: mark.say, onTap: mark.onPressed, child: const SizedBox.expand()),
          ),
    ];
  }

  /// The organs lie close together, so of all that a finger may mean it is the one whose middle is nearest.
  static BodyMark? _nearest(Offset finger, List<(BodyMark, Rect, Offset)> rooms) {
    final near = [
      for (final r in rooms)
        if (r.$2.contains(finger)) r,
    ]..sort((a, b) => (a.$3 - finger).distance.compareTo((b.$3 - finger).distance));
    return near.firstOrNull?.$1;
  }

  /// Large enough for a finger, and not beyond the edge of the picture.
  static Rect _forFinger(Rect room, Size size) {
    final wide = math.max(room.width, EmdSpace.target), high = math.max(room.height, EmdSpace.target);
    final left = (room.center.dx - wide / 2).clamp(0.0, math.max(0.0, size.width - wide)).toDouble();
    final top = (room.center.dy - high / 2).clamp(0.0, math.max(0.0, size.height - high)).toDouble();
    return Rect.fromLTWH(left, top, wide, high);
  }
}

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

/// The body goes softly into the page at its foot, it is not cut off.
class _Fade extends StatelessWidget {
  const _Fade();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [context.c.bg.withValues(alpha: 0), context.c.bg],
        ),
      ),
    ),
  );
}

class _Still extends StatelessWidget {
  const _Still(this.figure, this.layer, this.size);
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
