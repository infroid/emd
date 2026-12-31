import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:vector_math/vector_math.dart';

import 'body_part.dart';

/// A net as the engine wants it, read from one of our files. design-system/art/body3d/pack.py writes them and tells how the bytes lie.
class BodyNet {
  BodyNet._(this.points, this.corners, this.parts, this.shown, this.window);

  /// Numbers for each point: place 3, way out 3, first marks 2, second marks 2, colour and shade 4, tissue 4. What the marks say depends on
  /// the net. Person: the place on the picture. Inside: the number of the part. A true form: across and along its fibres, see tissue.fmat.
  static const wide = 18;
  final Float32List points;
  final Uint32List corners;
  final List<BodyPart> parts;

  /// So many corners stand in the body. What follows is only shown when someone asks for it.
  final int shown;

  /// Only for the person: the height of the neck, and of the crown.
  final List<double> window;

  int get count => points.length ~/ wide;

  /// What a file can hold beside the places: bits of the same number in pack.py.
  static const _picture = 1, _colour = 2, _tissue = 4, _fibres = 8;

  /// [mirrored] turns a left part into the right one.
  factory BodyNet.read(BodyNetKind kind, ByteData file, {bool mirrored = false}) {
    final bytes = file.buffer.asUint8List(file.offsetInBytes, file.lengthInBytes);
    if (ascii.decode(bytes.sublist(0, 4)) != 'EMB2') throw const FormatException('Not a body file');
    int number(int i) => file.getUint32(4 + 4 * i, Endian.little);
    final count = number(0), faces = number(1), holds = number(4);
    var at = 28;
    final list = jsonDecode(utf8.decode(bytes.sublist(at, at += number(2)))) as List<dynamic>;
    final points = Float32List(count * wide);

    /// Seven bits a byte, the sign in the lowest bit.
    int small() {
      var x = 0, shift = 0;
      while (true) {
        final b = bytes[at++];
        x |= (b & 127) << shift;
        if (b < 128) return x.isOdd ? -((x + 1) >> 1) : x >> 1;
        shift += 7;
      }
    }

    var x = 0, y = 0, z = 0;
    final hand = mirrored ? -1.0 : 1.0;
    for (var i = 0; i < points.length; i += wide) {
      points[i] = (x += small()) * 1e-4 * hand;
      points[i + 1] = (y += small()) * 1e-4;
      points[i + 2] = (z += small()) * 1e-4;
    }
    for (var i = 0; i < points.length; i += wide, at += 2) {
      var a = file.getInt8(at) / 127, b = file.getInt8(at + 1) / 127;
      final c = 1 - a.abs() - b.abs();
      if (c < 0) (a, b) = ((1 - b.abs()) * (a < 0 ? -1 : 1), (1 - a.abs()) * (b < 0 ? -1 : 1));
      final long = math.sqrt(a * a + b * b + c * c);
      points[i + 3] = a / long * hand;
      points[i + 4] = b / long;
      points[i + 5] = c / long;
    }
    if (holds & _colour > 0) {
      final colour = Float32List.fromList([for (var i = 0; i < 256; i++) math.pow(i / 252, 2).toDouble()]);
      for (var i = 0; i < points.length; i += wide, at += 4) {
        points[i + 10] = colour[bytes[at]];
        points[i + 11] = colour[bytes[at + 1]];
        points[i + 12] = colour[bytes[at + 2]];
        points[i + 13] = bytes[at + 3] / 252;
      }
    }
    if (holds & _picture > 0) {
      for (var i = 0; i < points.length; i += wide, at += 4) {
        points[i + 6] = file.getUint16(at, Endian.little) / 65535;
        points[i + 7] = file.getUint16(at + 2, Endian.little) / 65535;
      }
    }
    if (holds & _tissue > 0) {
      for (var i = 0; i < points.length; i += wide, at += 5) {
        for (var k = 0; k < 4; k++) {
          points[i + 14 + k] = bytes[at + k] / 255;
        }
        points[i + 9] = bytes[at + 4] / 255;
      }
    }
    if (holds & _fibres > 0) {
      var a = 0, b = 0, c = 0;
      for (var i = 0; i < points.length; i += wide) {
        points[i + 6] = (a += small()) * .05;
        points[i + 7] = (b += small()) * .05;
        points[i + 8] = (c += small()) * .5;
      }
    }
    final corners = Uint32List(faces * 3);
    for (var i = 0, high = 0; i < corners.length; i++) {
      final c = high - small();
      corners[i] = c;
      if (c == high) high++;
    }
    if (mirrored) {
      for (var i = 0; i < corners.length; i += 3) {
        final c = corners[i];
        corners[i] = corners[i + 1];
        corners[i + 1] = c;
      }
    }
    final parts = [for (final (i, p) in list.indexed) _part(kind, i, p as Map<String, dynamic>)];
    var shown = corners.length;
    for (final p in parts) {
      if (p.hidden) shown = math.min(shown, p.firstFace * 3);
      if (holds & (_picture | _tissue) > 0) continue;
      for (var i = p.firstPoint * wide; i < (p.firstPoint + p.points) * wide; i += wide) {
        points[i + 6] = p.id.toDouble();
      }
    }
    for (final p in parts) {
      final low = Vector3.all(double.infinity), high = Vector3.all(double.negativeInfinity);
      for (final q in parts.getRange(p.id, p.id + 1 + p.along)) {
        for (var i = q.firstPoint * wide; i < (q.firstPoint + q.points) * wide; i += wide) {
          for (var k = 0; k < 3; k++) {
            final v = points[i + k];
            if (v < low[k]) low[k] = v;
            if (v > high[k]) high[k] = v;
          }
        }
      }
      p.box
        ..min.setFrom(low)
        ..max.setFrom(high);
    }
    final window = (list.first as Map<String, dynamic>)['window'] as List<dynamic>? ?? const [];
    return BodyNet._(points, corners, parts, shown, [for (final x in window) (x as num).toDouble()]);
  }

  static BodyPart _part(BodyNetKind kind, int id, Map<String, dynamic> p) {
    final faces = p['faces'] as List<dynamic>, points = p['points'] as List<dynamic>;
    return BodyPart(
      net: kind,
      id: id,
      name: p['name'] as String,
      medical: p['medical'] as String? ?? '',
      side: p['side'] as String? ?? '',
      hidden: p['hidden'] as bool? ?? false,
      along: p['with'] as int? ?? 0,
      firstFace: faces[0] as int,
      faces: faces[1] as int,
      firstPoint: points[0] as int,
      points: points[1] as int,
      truth: p['true'] as String?,
      mirrored: p['mirrored'] as bool? ?? false,
      lies: switch (p['lies']) {
        final List<dynamic> m => Matrix4.fromList([for (final x in m) (x as num).toDouble()]),
        _ => null,
      },
      room: switch (p['room']) {
        final List<dynamic> r => (
          Vector3.array([for (final x in r.take(3)) (x as num).toDouble()]),
          Vector3.array([for (final x in r.skip(3)) (x as num).toDouble()]),
        ),
        _ => null,
      },
      turn: switch (p['turn']) {
        final List<dynamic> t => Vector3.array([for (final x in t) (x as num).toDouble()]),
        _ => null,
      },
    );
  }

  /// One part with what comes along, as a net of its own.
  (Float32List, Uint32List) alone(BodyPart part) {
    final last = parts[part.id + part.along], from = part.firstPoint;
    final p = Float32List.sublistView(points, from * wide, (last.firstPoint + last.points) * wide);
    final c = corners.sublist(part.firstFace * 3, (last.firstFace + last.faces) * 3);
    for (var i = 0; i < c.length; i++) {
      c[i] -= from;
    }
    return (p, c);
  }

  /// The part a line of sight meets first, and how far away. The line starts at [from] and goes along [way], both in the space of the body.
  (BodyPart, double)? meet(Vector3 from, Vector3 way) {
    final ox = from.x, oy = from.y, oz = from.z, dx = way.x, dy = way.y, dz = way.z;
    BodyPart? found;
    var nearest = double.infinity;
    final p = points;
    for (final part in parts) {
      if (part.hidden || !_crosses(part, from, way, nearest)) continue;
      for (var i = part.firstFace * 3; i < (part.firstFace + part.faces) * 3; i += 3) {
        final a = corners[i] * wide, b = corners[i + 1] * wide, c = corners[i + 2] * wide;
        final ax = p[a], ay = p[a + 1], az = p[a + 2];
        final ex = p[b] - ax, ey = p[b + 1] - ay, ez = p[b + 2] - az;
        final fx = p[c] - ax, fy = p[c + 1] - ay, fz = p[c + 2] - az;
        final hx = dy * fz - dz * fy, hy = dz * fx - dx * fz, hz = dx * fy - dy * fx;
        final det = ex * hx + ey * hy + ez * hz;
        if (det.abs() < 1e-14) continue;
        final sx = ox - ax, sy = oy - ay, sz = oz - az, u = (sx * hx + sy * hy + sz * hz) / det;
        if (u < 0 || u > 1) continue;
        final qx = sy * ez - sz * ey, qy = sz * ex - sx * ez, qz = sx * ey - sy * ex;
        final v = (dx * qx + dy * qy + dz * qz) / det;
        if (v < 0 || u + v > 1) continue;
        final t = (fx * qx + fy * qy + fz * qz) / det;
        if (t > 0 && t < nearest) (nearest, found) = (t, part);
      }
    }
    return found == null ? null : (found, nearest);
  }

  static bool _crosses(BodyPart part, Vector3 from, Vector3 way, double before) {
    var near = 0.0, far = before;
    for (var k = 0; k < 3; k++) {
      final a = (part.box.min[k] - from[k]) / way[k], b = (part.box.max[k] - from[k]) / way[k];
      near = math.max(near, math.min(a, b));
      far = math.min(far, math.max(a, b));
    }
    return near <= far;
  }
}
