import 'dart:math' as math;

import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'body_mark.dart';
import 'body_motion.dart';
import 'body_part.dart';
import 'body_still.dart';
import 'body_touch.dart';
import 'body_view.dart';

/// The body on a page of an app. A still picture stands there at once, and the living one takes its place as soon as it can be drawn. On a phone
/// or in a browser that cannot draw it, the picture stays, and its marks can still be touched.
class BodyStage extends StatefulWidget {
  const BodyStage({
    required this.motion,
    required this.figure,
    required this.label,
    this.closer,
    this.further,
    this.margin = 0,
    this.marks = const [],
    this.instead,
    this.onTouch,
    super.key,
  });
  final BodyMotion motion;
  final BodyFigure figure;

  /// It goes so much further than its place on both sides: out to the edges of the phone.
  final double margin;

  /// What a screen reader calls the picture.
  final String label;

  /// What it calls the two keys that go nearer and away again: for one hand, and for who cannot use two fingers. Without them it is a glance
  /// at the body among other things on a page: a finger turns it and touches a part, nobody goes nearer, and only the view it opens with is read.
  final String? closer, further;
  final List<BodyMark> marks;

  /// What stands for a part that is out while there is only the still picture.
  final Widget? instead;

  /// A part was touched, or the page beside it (null).
  final ValueChanged<BodyTouch?>? onTouch;

  /// The picture of a view on its key.
  static ImageProvider keyPicture(BodyFigure figure, BodyLayer view) =>
      AssetImage('assets/views/${figure.letter}_${view.name}.webp', package: 'emd_body3d');

  @override
  State<BodyStage> createState() => _BodyStageState();
}

class _BodyStageState extends State<BodyStage> {
  final _spots = ValueNotifier(const BodySpots({}, 0));

  /// The living body stands there, and it hides the still picture. Another figure comes up over the one before, so it stays like this.
  bool _living = false, _drawn = false, _failed = false;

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

  bool get _glance => widget.closer == null;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.label,
      button: _glance && widget.onTouch != null,
      onTap: _glance ? () => widget.onTouch?.call(null) : null,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = Size(box.maxWidth + 2 * widget.margin, box.maxHeight);
          return OverflowBox(
            maxWidth: size.width,
            child: SizedBox.fromSize(size: size, child: _page(context, size)),
          );
        },
      ),
    );
  }

  Widget _page(BuildContext context, Size size) {
    final m = widget.motion, away = m.asked != null || m.shown != null, still = context.still;
    const fade = Duration(milliseconds: 260);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // It goes once the living one stands before it, so that nobody sees the page between the two.
        if (!_drawn) ...[
          AnimatedOpacity(
            opacity: away ? 0 : 1,
            duration: still ? Duration.zero : fade,
            child: BodyStill(widget.figure, m.layer, size),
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
                glance: _glance,
                onTouch: widget.onTouch,
                onReady: (_) => setState(() => _living = true),
                onSeen: () => setState(() => _drawn = true),
                onFailed: (_) => setState(() {
                  _failed = true;
                  _living = _drawn = false;
                }),
                fallback: const SizedBox.expand(),
              ),
            ),
          ),
        if (!away) ..._marks(size),
        const Positioned(left: 0, right: 0, bottom: 0, height: 32, child: _Fade(down: true)),
        if (m.isNear) const Positioned(left: 0, right: 0, top: 0, height: 32, child: _Fade(down: false)),
        if (_living && !_glance)
          Positioned(
            right: widget.margin,
            bottom: 24,
            child: Row(
              spacing: 12,
              children: [
                if (m.isNear)
                  EmdKey(
                    EmdIcons.dash,
                    label: widget.further!,
                    size: EmdSpace.target,
                    onPressed: () => m.closer(nearer: false),
                  ),
                EmdKey(
                  EmdIcons.plus,
                  label: widget.closer!,
                  size: EmdSpace.target,
                  onPressed: m.canGoCloser ? () => m.closer(nearer: true) : null,
                ),
              ],
            ),
          ),
      ],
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
            onTapUp: (d) => switch (_nearest(d.localPosition, rooms)) {
              final mark? => mark.onPressed(),
              null => widget.onTouch?.call(null),
            },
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

/// The body goes softly into the page at its foot, and from near at its top too. It is not cut off.
class _Fade extends StatelessWidget {
  const _Fade({required this.down});
  final bool down;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: down ? Alignment.topCenter : Alignment.bottomCenter,
          end: down ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [context.c.bg.withValues(alpha: 0), context.c.bg],
        ),
      ),
    ),
  );
}
