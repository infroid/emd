import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:vector_math/vector_math.dart';

import 'body_part.dart';

/// A part on a line of sight, and how far away it is.
typedef BodyHit = (BodyPart part, double far);

/// A net as the engine wants it, read from one of our files. design-system/art/body3d/pack.py writes them and tells how the bytes lie.
class BodyNet {
  BodyNet._(this.points, this.corners, this.parts, this.shown, this.window);

  /// Numbers for each point: place 3, way out 3, first marks 2, second marks 2, colour and shade 4, tissue 4. What the marks say depends on
  /// the net. Person: the place on the picture. Inside: the number of the part. A true form: across and along its fibres, see tissue.fmat. There
  /// the number of the detail stands before the shade: 3.45 is detail 3, half in the shade.
  static const wide = 18;
  final Float32List points;
  final Uint32List corners;
  final List<BodyPart> parts;

  /// So many corners stand in the body. What follows is only shown when someone asks for it.
  final int shown;

  /// Only for the person: the height of the neck, and of the crown, then where the shirt ends: its height and the middle of the neck, see
  /// person.fmat.
  final List<double> window;

  int get count => points.length ~/ wide;

  /// What lies within a part and round it, the largest first: the valves in the heart, the lobes of the brain.
  List<BodyPart> around(BodyPart part) {
    final box = Aabb3.copy(part.box);
    double room(BodyPart p) => p.size.x * p.size.y * p.size.z;
    return [
      for (final p in parts)
        if (p != part && !p.quiet && box.containsVector3(p.middle) && room(p) < room(part)) p,
    ]..sort((a, b) => room(b).compareTo(room(a)));
  }

  /// What a file can hold beside the places: bits of the same number in pack.py.
  static const _picture = 1, _colour = 2, _tissue = 4, _fibres = 8;

  /// [mirrored] turns a left part into the right one.
  factory BodyNet.read(BodyNetKind kind, ByteData file, {bool mirrored = false}) {
    final bytes = file.buffer.asUint8List(file.offsetInBytes, file.lengthInBytes);
    if (ascii.decode(bytes.sublist(0, 4)) != 'EMB3') throw const FormatException('Not a body file');
    int number(int i) => file.getUint32(4 + 4 * i, Endian.little);
    final count = number(0), holds = number(3), text = 28 + number(2);
    final list = jsonDecode(utf8.decode(bytes.sublist(28, text))) as List<dynamic>;
    final rows = _Rows(bytes, text + number(4) + number(5));
    final way = _Way(count, number(1))..go(bytes, text, _Rows(bytes, text + number(4)));
    final corners = way.corners, points = Float32List(count * wide), hand = mirrored ? -1.0 : 1.0;

    /// Writes a row of numbers to their [place] in every point. [flat]: a point is like the two of the edge it was met from.
    Int32List row(int place, double unit, {bool flat = false}) {
      final row = way.row(rows, flat: flat);
      for (var i = 0, to = place; i < count; i++, to += wide) {
        points[to] = row[i] * unit;
      }
      return row;
    }

    final x = row(0, 1e-4 * hand), y = row(1, 1e-4), z = row(2, 1e-4);
    _waysOut(points, _bare(corners, x, y, z), rows, hand);
    if (holds & _colour > 0) {
      for (var k = 10; k < 14; k++) {
        row(k, 1 / 63, flat: true);
      }
      for (var i = 0; i < points.length; i += wide) {
        points[i + 10] *= points[i + 10];
        points[i + 11] *= points[i + 11];
        points[i + 12] *= points[i + 12];
      }
    }
    if (holds & _picture > 0) {
      row(6, 1 / 65535);
      row(7, 1 / 65535);
    }
    if (holds & _tissue > 0) {
      for (final k in const [14, 15, 16, 17, 9]) {
        row(k, 1 / 51, flat: true);
      }
    }
    if (holds & _fibres > 0) {
      row(6, .05);
      row(7, .05);
      row(8, .5);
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
    final truth = holds & _tissue > 0;
    if (truth) {
      for (var i = 13; i < points.length; i += wide) {
        points[i] *= .9;
      }
    }
    for (final p in parts) {
      if (p.hidden && !truth) shown = math.min(shown, p.firstFace * 3);
      if (holds & _picture > 0 || (truth && p.id == 0)) continue;
      for (var i = p.firstPoint * wide; i < (p.firstPoint + p.points) * wide; i += wide) {
        points[i + (truth ? 13 : 6)] += p.id;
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

  /// The ways out as the places alone say them: each triangle pulls at its points as much as it is large.
  static Float64List _bare(Uint32List corners, Int32List x, Int32List y, Int32List z) {
    final out = Float64List(x.length * 3);
    for (var i = 0; i < corners.length; i += 3) {
      final a = corners[i], b = corners[i + 1], c = corners[i + 2];
      final ex = x[b] - x[a], ey = y[b] - y[a], ez = z[b] - z[a], fx = x[c] - x[a], fy = y[c] - y[a], fz = z[c] - z[a];
      final nx = ey * fz - ez * fy, ny = ez * fx - ex * fz, nz = ex * fy - ey * fx;
      for (final p in [a * 3, b * 3, c * 3]) {
        out[p] += nx;
        out[p + 1] += ny;
        out[p + 2] += nz;
      }
    }
    return out;
  }

  /// The file holds how far the true ways out are from the [bare] ones, both as places on an octahedron.
  static void _waysOut(Float32List points, Float64List bare, _Rows rows, double hand) {
    final count = bare.length ~/ 3, flat = Int32List(count * 2);
    for (var i = 0; i < count; i++) {
      final x = bare[i * 3],
          y = bare[i * 3 + 1],
          z = bare[i * 3 + 2],
          all = math.max(x.abs() + y.abs() + z.abs(), 1e-9);
      var a = x / all, b = y / all;
      if (z / all < 0) (a, b) = ((1 - b.abs()) * (a >= 0 ? 1 : -1), (1 - a.abs()) * (b >= 0 ? 1 : -1));
      flat[i * 2] = (a * 127 + .5).floor();
      flat[i * 2 + 1] = (b * 127 + .5).floor();
    }
    for (var k = 0; k < 2; k++) {
      for (var i = k; i < flat.length; i += 2) {
        flat[i] = (flat[i] + rows.next() + 127) % 255 - 127;
      }
    }
    for (var i = 0, to = 3; i < flat.length; i += 2, to += wide) {
      var a = flat[i] / 127, b = flat[i + 1] / 127;
      final c = 1 - a.abs() - b.abs();
      if (c < 0) (a, b) = ((1 - b.abs()) * (a < 0 ? -1 : 1), (1 - a.abs()) * (b < 0 ? -1 : 1));
      final long = math.sqrt(a * a + b * b + c * c);
      points[to] = a / long * hand;
      points[to + 1] = b / long;
      points[to + 2] = c / long;
    }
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
      quiet: p['quiet'] as bool? ?? false,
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
      see: (p['see'] as int? ?? 0) * math.pi / 180,
      details: [
        for (final (i, d) in (p['details'] as List<dynamic>? ?? const []).cast<List<dynamic>>().indexed)
          BodyDetail(i + 1, d[0] as String, d[1] as String),
      ],
    );
  }

  /// Marks a part that the head hides as a whole, so that no tip of it comes out below.
  void inHead(BodyPart p) {
    for (var i = p.firstPoint * wide; i < (p.firstPoint + p.points) * wide; i += wide) {
      points[i + 7] = 1;
    }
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

  /// All parts that a line of sight goes through, the nearest first, hidden ones too, but no quiet one. The line starts at [from] and goes along [way], both in
  /// the space of the body. How far away each one is, is told in lengths of [way].
  List<BodyHit> meet(Vector3 from, Vector3 way, {Iterable<BodyPart>? among}) {
    final ox = from.x, oy = from.y, oz = from.z, dx = way.x, dy = way.y, dz = way.z;
    final found = <BodyHit>[], p = points;
    for (final part in among ?? parts) {
      if (part.quiet || !_crosses(part, from, way)) continue;
      var nearest = double.infinity;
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
        if (t > 0 && t < nearest) nearest = t;
      }
      if (nearest.isFinite) found.add((part, nearest));
    }
    return found..sort((a, b) => a.$2.compareTo(b.$2));
  }

  static bool _crosses(BodyPart part, Vector3 from, Vector3 way) {
    var near = 0.0, far = double.infinity;
    for (var k = 0; k < 3; k++) {
      final a = (part.box.min[k] - from[k]) / way[k], b = (part.box.max[k] - from[k]) / way[k];
      near = math.max(near, math.min(a, b));
      far = math.min(far, math.max(a, b));
    }
    return near <= far;
  }
}

/// Whole numbers one after the other: seven bits a byte, the sign in the lowest bit.
class _Rows {
  _Rows(this._bytes, this._at);
  final Uint8List _bytes;
  int _at;

  int next() {
    var x = 0, shift = 0;
    while (true) {
      final b = _bytes[_at++];
      x |= (b & 127) << shift;
      if (b < 128) return x.isOdd ? -((x + 1) >> 1) : x >> 1;
      shift += 7;
    }
  }
}

/// The way over a net, from triangle to triangle: `the_way` in pack.py, read backwards.
class _Way {
  _Way(this._count, int faces)
    : corners = Uint32List(faces * 3),
      _near = Int32List(_count * 3),
      _leads = Int32List(_count)..fillRange(0, _count, -1),
      _comes = Int32List(_count)..fillRange(0, _count, -1),
      _edges = Int32List(faces * 3 * _five);

  final int _count;
  final Uint32List corners;

  /// For each point the two of the edge it was met from and the one across it. Where a piece begins only the first, or none: -1.
  final Int32List _near;

  /// The edges that wait for a neighbour: from, to, across, the one before it that leads from the same point, and the one that comes to the
  /// same point. Beside them the newest of each point.
  final Int32List _edges, _leads, _comes;
  static const _five = 5;
  int _points = 0, _corner = 0, _made = 0;

  static const _border = 0, _new = 1, _next = 2, _before = 3;

  void go(Uint8List way, int at, _Rows known) {
    final wait = Int32List(corners.length);
    var waiting = 0;

    void add(int a, int b, int c) {
      corners[_corner++] = a;
      corners[_corner++] = b;
      corners[_corner++] = c;
      for (final (p, q, x) in [(a, b, c), (b, c, a), (c, a, b)]) {
        final e = _find(p, q);
        if (e >= 0) {
          _close(e);
        } else if (_find(q, p) < 0) {
          wait[waiting++] = _open(q, p, x);
        }
      }
    }

    int first() => switch (known.next()) {
      0 => _meet(_points - 1, -1, -1),
      final back => _points - back,
    };

    while (_corner < corners.length) {
      at++; // it says that a piece begins, and nothing else can come here
      final a = first(), b = first(), c = first();
      add(a, b, c);
      while (waiting > 0) {
        final e = wait[--waiting] * _five, u = _edges[e], v = _edges[e + 1];
        if (u < 0) continue;
        final step = way[at++];
        if (step == _border) {
          _close(e ~/ _five);
          continue;
        }
        add(u, v, switch (step) {
          _new => _meet(u, v, _edges[e + 2]),
          _next => _edges[_leads[v] * _five + 1],
          _before => _edges[_comes[u] * _five],
          _ => _points - known.next(),
        });
      }
    }
  }

  int _meet(int a, int b, int across) {
    _near[_points * 3] = a;
    _near[_points * 3 + 1] = b;
    _near[_points * 3 + 2] = across;
    return _points++;
  }

  int _find(int from, int to) {
    var e = _leads[from];
    while (e >= 0 && _edges[e * _five + 1] != to) {
      e = _edges[e * _five + 3];
    }
    return e;
  }

  int _open(int from, int to, int across) {
    final e = _made++, i = e * _five;
    _edges[i] = from;
    _edges[i + 1] = to;
    _edges[i + 2] = across;
    _edges[i + 3] = _leads[from];
    _edges[i + 4] = _comes[to];
    _leads[from] = _comes[to] = e;
    return e;
  }

  void _close(int edge) {
    void take(Int32List newest, int point, int next) {
      final rest = _edges[edge * _five + next];
      var e = newest[point];
      if (e == edge) {
        newest[point] = rest;
        return;
      }
      while (_edges[e * _five + next] != edge) {
        e = _edges[e * _five + next];
      }
      _edges[e * _five + next] = rest;
    }

    take(_leads, _edges[edge * _five], 3);
    take(_comes, _edges[edge * _five + 1], 4);
    _edges[edge * _five] = -1;
  }

  /// One number of every point. The row holds how far it is from what its neighbours say.
  Int32List row(_Rows rows, {required bool flat}) {
    final out = Int32List(_count);
    for (var i = 0, n = 0; i < _count; i++, n += 3) {
      final a = _near[n], b = _near[n + 1];
      final guess = a < 0
          ? 0
          : b < 0
          ? out[a]
          : flat
          ? (out[a] + out[b]) >> 1
          : out[a] + out[b] - out[_near[n + 2]];
      out[i] = guess + rows.next();
    }
    return out;
  }
}
