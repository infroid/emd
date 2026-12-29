import 'package:flutter/widgets.dart';

/// Reads the path data of an SVG: the commands M, L, H, V, C, S, A and Z, with capitals or without.
Path svgPath(String data) {
  final path = Path(), marks = RegExp(r'[a-zA-Z]|-?(?:\d*\.\d+|\d+)').allMatches(data).map((m) => m[0]!).toList();
  var i = 0, command = '';
  var at = Offset.zero, from = Offset.zero, bend = Offset.zero;
  double number() => double.parse(marks[i++]);
  Offset point(bool relative) {
    final p = Offset(number(), number());
    return relative ? at + p : p;
  }

  while (i < marks.length) {
    if (RegExp('[a-zA-Z]').hasMatch(marks[i])) command = marks[i++];
    final near = command == command.toLowerCase();
    switch (command.toUpperCase()) {
      case 'M':
        at = from = point(near);
        path.moveTo(at.dx, at.dy);
        command = near ? 'l' : 'L';
      case 'L':
        at = point(near);
        path.lineTo(at.dx, at.dy);
      case 'H':
        at = Offset(number() + (near ? at.dx : 0), at.dy);
        path.lineTo(at.dx, at.dy);
      case 'V':
        at = Offset(at.dx, number() + (near ? at.dy : 0));
        path.lineTo(at.dx, at.dy);
      case 'C' || 'S':
        final a = command.toUpperCase() == 'C' ? point(near) : at * 2 - bend, b = point(near), end = point(near);
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        at = end;
        bend = b;
        continue;
      case 'A':
        final radius = Radius.elliptical(number(), number()),
            turn = number(),
            large = number() == 1,
            sweep = number() == 1;
        at = point(near);
        path.arcToPoint(at, radius: radius, rotation: turn, largeArc: large, clockwise: sweep);
      case 'Z':
        path.close();
        at = from;
      default:
        throw FormatException('Not a path command: $command', data);
    }
    bend = at;
  }
  return path;
}
