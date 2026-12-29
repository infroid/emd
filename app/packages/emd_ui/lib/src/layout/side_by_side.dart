import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Two parts on one line: [end] takes what it needs, up to [most] of the width, and [start] gets the rest and wraps.
/// A plain [Row] cannot do this: there the end pushes the start out, or both get a fixed share.
class SideBySide extends MultiChildRenderObjectWidget {
  SideBySide({super.key, required Widget start, required Widget end, this.gap = 16, this.most = .6, this.top = false})
    : super(children: [start, end]);
  final double gap, most;

  /// Lines both up on the first line of words, instead of the middle.
  final bool top;

  @override
  RenderBox createRenderObject(BuildContext context) => _RenderSides(gap, most, top);

  @override
  void updateRenderObject(BuildContext context, covariant RenderBox renderObject) =>
      (renderObject as _RenderSides).set(gap, most, top);
}

class _SideData extends ContainerBoxParentData<RenderBox> {}

class _RenderSides extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _SideData>, RenderBoxContainerDefaultsMixin<RenderBox, _SideData> {
  _RenderSides(this.gap, this.most, this.top);
  double gap, most;
  bool top;

  void set(double toGap, double toMost, bool toTop) {
    if (gap == toGap && most == toMost && top == toTop) return;
    gap = toGap;
    most = toMost;
    top = toTop;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SideData) child.parentData = _SideData();
  }

  (Size, Size) _measure(double width, Size Function(RenderBox, BoxConstraints) lay) {
    final end = lay(lastChild!, BoxConstraints(maxWidth: width * most));
    final left = math.max(0.0, width - end.width - (end.width > 0 ? gap : 0));
    return (lay(firstChild!, BoxConstraints(minWidth: left, maxWidth: left)), end);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (a, b) = _measure(constraints.maxWidth, (child, box) => child.getDryLayout(box));
    return constraints.constrain(Size(constraints.maxWidth, math.max(a.height, b.height)));
  }

  @override
  void performLayout() {
    assert(constraints.hasBoundedWidth, 'SideBySide needs a width.');
    final (a, b) = _measure(constraints.maxWidth, (child, box) {
      child.layout(box, parentUsesSize: true);
      return child.size;
    });
    size = constraints.constrain(Size(constraints.maxWidth, math.max(a.height, b.height)));
    double y(RenderBox child, Size s) => top ? 0 : (size.height - s.height) / 2;
    (firstChild!.parentData! as _SideData).offset = Offset(0, y(firstChild!, a));
    (lastChild!.parentData! as _SideData).offset = Offset(size.width - b.width, y(lastChild!, b));
  }

  double _tall(double width, double Function(RenderBox, double) of) {
    final end = math.min(width * most, lastChild!.getMaxIntrinsicWidth(double.infinity));
    return math.max(of(firstChild!, math.max(0, width - end - gap)), of(lastChild!, end));
  }

  @override
  double computeMinIntrinsicHeight(double width) => _tall(width, (c, w) => c.getMinIntrinsicHeight(w));
  @override
  double computeMaxIntrinsicHeight(double width) => _tall(width, (c, w) => c.getMaxIntrinsicHeight(w));
  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild!.getMinIntrinsicWidth(height) + gap + lastChild!.getMinIntrinsicWidth(height);
  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height) + gap + lastChild!.getMaxIntrinsicWidth(height);
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);
  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
