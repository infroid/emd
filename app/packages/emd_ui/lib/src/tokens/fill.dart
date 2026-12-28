import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What a part is filled with: one colour, a slope of colours at an angle, or a ball lit from a point.
/// The geometry is that of CSS, so a value from the mockup can be copied as it is.
@immutable
sealed class EmdFill {
  const EmdFill();
  const factory EmdFill.flat(Color color) = FlatFill;

  /// `linear-gradient(<angle>deg, …)`: 0 points up, 90 to the right.
  const factory EmdFill.slope(double angle, List<Color> colors, [List<double>? stops]) = SlopeFill;

  /// `radial-gradient(circle at <x> <y>, …)`, with [at] from 0 to 1 in both directions.
  const factory EmdFill.ball(Offset at, List<Color> colors, [List<double>? stops]) = BallFill;

  Paint paint(Rect rect);
}

final class FlatFill extends EmdFill {
  const FlatFill(this.color);
  final Color color;

  @override
  Paint paint(Rect rect) => Paint()..color = color;

  @override
  bool operator ==(Object other) => other is FlatFill && other.color == color;
  @override
  int get hashCode => color.hashCode;
}

final class SlopeFill extends EmdFill {
  const SlopeFill(this.angle, this.colors, [this.stops]);
  final double angle;
  final List<Color> colors;
  final List<double>? stops;

  @override
  Paint paint(Rect rect) {
    final a = angle * math.pi / 180, way = Offset(math.sin(a), -math.cos(a));
    final half = way * ((rect.width * way.dx.abs() + rect.height * way.dy.abs()) / 2);
    return Paint()..shader = ui.Gradient.linear(rect.center - half, rect.center + half, colors, stops ?? _even(colors));
  }

  @override
  bool operator ==(Object other) =>
      other is SlopeFill && other.angle == angle && listEquals(other.colors, colors) && listEquals(other.stops, stops);
  @override
  int get hashCode => Object.hash(angle, Object.hashAll(colors));
}

final class BallFill extends EmdFill {
  const BallFill(this.at, this.colors, [this.stops]);
  final Offset at;
  final List<Color> colors;
  final List<double>? stops;

  @override
  Paint paint(Rect rect) {
    final from = rect.topLeft + Offset(rect.width * at.dx, rect.height * at.dy);
    final far = [rect.topLeft, rect.topRight, rect.bottomLeft, rect.bottomRight].map((p) => (p - from).distance);
    return Paint()..shader = ui.Gradient.radial(from, far.reduce(math.max), colors, stops ?? _even(colors));
  }

  @override
  bool operator ==(Object other) =>
      other is BallFill && other.at == at && listEquals(other.colors, colors) && listEquals(other.stops, stops);
  @override
  int get hashCode => Object.hash(at, Object.hashAll(colors));
}

List<double> _even(List<Color> colors) => [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
