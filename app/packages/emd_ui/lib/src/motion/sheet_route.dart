import 'package:flutter/widgets.dart';

import '../material/lift.dart';
import '../theme/emd_theme.dart';
import '../tokens/motion.dart';

/// Opens a sheet over the page. [builder] returns an `EmdSheet`, or a widget of the feature that builds one.
/// [close] is what a screen reader calls the page behind: "Close".
Future<T?> showEmdSheet<T>(
  BuildContext context, {
  required String close,
  required WidgetBuilder builder,
  bool canDismiss = true,
}) => Navigator.of(context).push<T>(
  EmdSheetRoute<T>(
    builder: builder,
    close: close,
    scrim: context.c.scrim,
    still: context.still,
    canDismiss: canDismiss,
  ),
);

/// The page behind goes flat and the sheet lifts out of the bottom edge. A tap beside it, Escape, Back and a pull at the
/// handle close it. The focus returns to where it was.
class EmdSheetRoute<T> extends PopupRoute<T> {
  EmdSheetRoute({
    required this.builder,
    required this.close,
    required this.scrim,
    required this.still,
    this.canDismiss = true,
  });
  final WidgetBuilder builder;
  final String close;
  final Color scrim;
  final bool still, canDismiss;

  /// How far a finger has pulled it down.
  final pulled = ValueNotifier<double>(0);

  @override
  bool get barrierDismissible => canDismiss;
  @override
  String get barrierLabel => close;
  @override
  Color get barrierColor => scrim;
  @override
  Curve get barrierCurve => EmdMotion.settle;
  @override
  Duration get transitionDuration => still ? EmdMotion.fade : EmdMotion.sheet;
  @override
  Duration get reverseTransitionDuration => still ? EmdMotion.fade : EmdMotion.sheetOut;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      _SheetView(route: this, animation: animation);

  @override
  void dispose() {
    pulled.dispose();
    super.dispose();
  }
}

class _SheetView extends StatefulWidget {
  const _SheetView({required this.route, required this.animation});
  final EmdSheetRoute<dynamic> route;
  final Animation<double> animation;

  @override
  State<_SheetView> createState() => _SheetViewState();
}

class _SheetViewState extends State<_SheetView> {
  late final _up = CurvedAnimation(
    parent: widget.animation,
    curve: EmdMotion.spring,
    reverseCurve: EmdMotion.leave.flipped,
  );
  late final _lift = TweenLift(widget.animation);

  @override
  void dispose() {
    _up.dispose();
    _lift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = widget.route.still;
    final sheet = Align(
      alignment: Alignment.bottomCenter,
      child: LiftScope(
        lift: still ? Lift.full : _lift,
        // on a computer it is as wide as on a large phone
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Builder(builder: widget.route.builder),
        ),
      ),
    );
    return AnimatedBuilder(
      animation: Listenable.merge([_up, widget.route.pulled]),
      builder: (context, sheet) => IgnorePointer(
        ignoring: widget.animation.status == AnimationStatus.forward && widget.animation.value < .65,
        child: still
            ? Opacity(opacity: widget.animation.value, child: sheet)
            : FractionalTranslation(
                translation: Offset(0, 1 - _up.value),
                child: Transform.translate(offset: Offset(0, widget.route.pulled.value), child: sheet),
              ),
      ),
      child: sheet,
    );
  }
}
