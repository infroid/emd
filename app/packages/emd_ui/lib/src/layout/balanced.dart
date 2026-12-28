import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Breaks the words below it into lines of about the same length, so no single word is left on the last line.
class Balanced extends SingleChildRenderObjectWidget {
  const Balanced({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBalanced();
}

class _RenderBalanced extends RenderProxyBox {
  /// The narrowest width that needs no more lines than the full one.
  double _width(double full) {
    if (!full.isFinite || child == null) return full;
    final tall = child!.getMinIntrinsicHeight(full);
    if (child!.getMaxIntrinsicWidth(double.infinity) <= full) return full;
    var lo = full * .4, hi = full;
    for (var i = 0; i < 7; i++) {
      final m = (lo + hi) / 2;
      child!.getMinIntrinsicHeight(m) > tall ? lo = m : hi = m;
    }
    return hi;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(child!.getDryLayout(BoxConstraints(maxWidth: _width(constraints.maxWidth))));

  @override
  void performLayout() {
    child!.layout(BoxConstraints(maxWidth: _width(constraints.maxWidth)), parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }

  /// The words may be narrower than the box that they were given: keep them in its middle.
  double get _indent => (size.width - child!.size.width) / 2;

  @override
  void paint(PaintingContext context, Offset offset) => context.paintChild(child!, offset + Offset(_indent, 0));
  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) => transform.translateByDouble(_indent, 0, 0, 1);
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => result.addWithPaintOffset(
    offset: Offset(_indent, 0),
    position: position,
    hitTest: (result, at) => child!.hitTest(result, position: at),
  );
}
