import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Breaks the words below it into lines of about the same length, so no single word is left on the last line.
class Balanced extends SingleChildRenderObjectWidget {
  const Balanced({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBalanced();
}

class _RenderBalanced extends RenderProxyBox {
  /// The narrowest width that needs no more lines than the full one, and breaks no word.
  double _width(double full) {
    if (!full.isFinite || child == null) return full;
    final tall = _height(full);
    if (child!.getMaxIntrinsicWidth(double.infinity) <= full) return full;
    var lo = math.max(full * .4, child!.getMinIntrinsicWidth(double.infinity).ceilToDouble()), hi = full;
    if (lo >= full) return full;
    for (var i = 0; i < 7; i++) {
      final m = (lo + hi) / 2;
      _height(m) > tall ? lo = m : hi = m;
    }
    return hi;
  }

  /// How high all the words are. Words with a limit of lines would hide that they no longer fit.
  double _height(double width) {
    RenderBox? words = child;
    // another part may keep the words whole in between
    while (words is RenderProxyBox) {
      words = words.child;
    }
    if (words is! RenderParagraph || words.maxLines == null) return child!.getMinIntrinsicHeight(width);
    final all = TextPainter(
      text: words.text,
      textDirection: words.textDirection,
      textScaler: words.textScaler,
      strutStyle: words.strutStyle,
      textHeightBehavior: words.textHeightBehavior,
      locale: words.locale,
    )..layout(maxWidth: width);
    final height = all.height;
    all.dispose();
    return height;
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
