import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../material/lift.dart';
import '../theme/emd_theme.dart';
import '../tokens/motion.dart';
import 'sheet_route.dart';
import 'touch_origin.dart';

/// A page of the app. It opens from the place that was touched: a ridge runs out through the sheet, the old shapes sink
/// and the new ones rise behind it. Back runs the same way home. With reduced motion it fades.
class RidgePage<T> extends Page<T> {
  const RidgePage({
    required this.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
    super.canPop,
    super.onPopInvoked,
    this.plain = false,
  });
  final Widget child;

  /// Opens at once, for the first page and for a change of tab with nothing touched.
  final bool plain;

  @override
  Route<T> createRoute(BuildContext context) => _RidgeRoute<T>(page: this, still: context.still || plain);
}

class _RidgeRoute<T> extends PageRoute<T> {
  _RidgeRoute({required RidgePage<T> page, required this.still}) : origin = TouchOrigin.last, super(settings: page);

  final bool still;
  final Offset? origin;
  double under = 0;

  RidgePage<T> get _page => settings as RidgePage<T>;

  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get maintainState => true;
  @override
  Duration get transitionDuration => still ? EmdMotion.fade : EmdMotion.page;
  @override
  Duration get reverseTransitionDuration => still ? EmdMotion.fade : EmdMotion.pageBack;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) => nextRoute is PageRoute || nextRoute is EmdSheetRoute;

  /// A page sinks all the way under a page, but only most of the way under a sheet.
  @override
  void didChangeNext(Route<dynamic>? nextRoute) {
    if (nextRoute != null) under = nextRoute is EmdSheetRoute ? .12 : 0;
    super.didChangeNext(nextRoute);
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      Semantics(scopesRoute: true, explicitChildNodes: true, child: _page.child);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _RidgeView(route: this, entering: animation, covered: secondaryAnimation, child: child);
}

class _RidgeView extends StatefulWidget {
  const _RidgeView({required this.route, required this.entering, required this.covered, required this.child});
  final _RidgeRoute<dynamic> route;
  final Animation<double> entering, covered;
  final Widget child;

  @override
  State<_RidgeView> createState() => _RidgeViewState();
}

class _RidgeViewState extends State<_RidgeView> {
  late final _lift = PageLift(entering: widget.entering, covered: widget.covered, origin: Offset.zero, reach: 1);

  @override
  void dispose() {
    _lift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.route.still) {
      return FadeTransition(
        opacity: widget.entering,
        child: _Guard(widget.entering, child: widget.child),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest, at = _start(size);
        final reach =
            [
              for (final p in [
                Offset.zero,
                Offset(size.width, 0),
                Offset(0, size.height),
                Offset(size.width, size.height),
              ])
                (p - at).distance,
            ].reduce(math.max) +
            60;
        final home = context.findRenderObject();
        _lift
          ..under = widget.route.under
          ..origin = home is RenderBox && home.hasSize ? home.localToGlobal(at) : at
          ..reach = reach;
        return CustomPaint(
          foregroundPainter: _RidgePainter(widget.entering, at, reach, context.c.shade, context.c.light),
          child: ClipPath(
            clipper: _Opening(widget.entering, at, reach),
            child: _Guard(
              widget.entering,
              child: LiftScope(
                lift: _lift,
                child: _EdgeSwipe(route: widget.route, child: widget.child),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Where it was touched, in this page. In the middle, a little low, if nothing was.
  Offset _start(Size size) {
    final box = context.findRenderObject(), from = widget.route.origin;
    if (from == null) return Offset(size.width / 2, size.height * .55);
    final here = box is RenderBox && box.hasSize ? box.globalToLocal(from) : from;
    return Offset(here.dx.clamp(0, size.width), here.dy.clamp(0, size.height));
  }
}

/// The hole through which the new page shows. It grows with the ridge.
class _Opening extends CustomClipper<Path> {
  _Opening(this.by, this.at, this.reach) : super(reclip: by);
  final Animation<double> by;
  final Offset at;
  final double reach;

  @override
  Path getClip(Size size) => by.isCompleted
      ? (Path()..addRect((Offset.zero & size).inflate(80)))
      : (Path()..addOval(Rect.fromCircle(center: at, radius: EmdMotion.run.transform(by.value) * reach)));

  @override
  bool shouldReclip(_Opening old) => old.at != at || old.reach != reach || old.by != by;
}

/// The ridge itself: a soft bump in the shape of a ring, lit from the top left like everything else.
class _RidgePainter extends CustomPainter {
  _RidgePainter(this.by, this.at, this.reach, this.shade, this.light) : super(repaint: by);
  final Animation<double> by;
  final Offset at;
  final double reach;
  final Color shade, light;

  @override
  void paint(Canvas canvas, Size size) {
    final v = by.value;
    if (v <= 0 || v >= 1) return;
    final strong = v < .6 ? 1.0 : (1 - v) / .4, r = EmdMotion.run.transform(v) * reach;
    Paint pen(Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9)
      ..color = c.withValues(alpha: c.a * strong);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawCircle(at + const Offset(9, 9), r, pen(shade))
      ..drawCircle(at - const Offset(9, 9), r, pen(light))
      ..restore();
  }

  @override
  bool shouldRepaint(_RidgePainter old) => old.at != at || old.reach != reach || old.shade != shade;
}

/// The second tap of a double tap must not land on the page that has just opened. A page you come back to is ready at once.
class _Guard extends StatelessWidget {
  const _Guard(this.entering, {required this.child});
  final Animation<double> entering;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: entering,
    builder: (context, child) => IgnorePointer(
      ignoring:
          entering.status == AnimationStatus.reverse ||
          (entering.status == AnimationStatus.forward && entering.value < .72),
      child: child,
    ),
    child: child,
  );
}

/// A swipe from the left edge goes back, as on every phone. The page then folds back to the finger.
class _EdgeSwipe extends StatefulWidget {
  const _EdgeSwipe({required this.route, required this.child});
  final _RidgeRoute<dynamic> route;
  final Widget child;

  @override
  State<_EdgeSwipe> createState() => _EdgeSwipeState();
}

class _EdgeSwipeState extends State<_EdgeSwipe> {
  double _far = 0;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      widget.child,
      if (!widget.route.isFirst)
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: 18,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onHorizontalDragStart: (_) => _far = 0,
            onHorizontalDragUpdate: (d) => _far += d.delta.dx,
            onHorizontalDragEnd: (d) =>
                _far > 60 || (d.primaryVelocity ?? 0) > 500 ? Navigator.maybePop(context) : null,
          ),
        ),
    ],
  );
}
