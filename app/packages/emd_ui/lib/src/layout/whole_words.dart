import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Keeps every word below it in one piece. Where the longest one is wider than its place, as with large letters on a small
/// phone, all of them get a little smaller.
class WholeWords extends SingleChildRenderObjectWidget {
  const WholeWords({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWholeWords();
}

class _RenderWholeWords extends RenderProxyBox {
  /// How much smaller the words are drawn.
  var _scale = 1.0;

  /// The width the words need, and the scale that brings them into [full].
  (double, double) _fit(double full) {
    final longest = child!.getMinIntrinsicWidth(double.infinity).ceilToDouble();
    return full > 0 && longest > full ? (longest, full / longest) : (full, 1);
  }

  @override
  double computeMinIntrinsicHeight(double width) => computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) {
    final (wide, scale) = _fit(width);
    return child!.getMaxIntrinsicHeight(wide) * scale;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (wide, scale) = _fit(constraints.maxWidth);
    return constraints.constrain(child!.getDryLayout(BoxConstraints(maxWidth: wide)) * scale);
  }

  @override
  void performLayout() {
    final (wide, scale) = _fit(constraints.maxWidth);
    child!.layout(BoxConstraints(maxWidth: wide), parentUsesSize: true);
    _scale = scale;
    size = constraints.constrain(child!.size * scale);
  }

  Matrix4 get _drawn =>
      Matrix4.translationValues((size.width - child!.size.width * _scale) / 2, 0, 0)
        ..scaleByDouble(_scale, _scale, 1, 1);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.multiply(_drawn);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => result.addWithPaintTransform(
    transform: _drawn,
    position: position,
    hitTest: (result, at) => child!.hitTest(result, position: at),
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    layer = context.pushTransform(needsCompositing, offset, _drawn, super.paint, oldLayer: layer as TransformLayer?);
  }
}
