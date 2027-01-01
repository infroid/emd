import 'dart:io';
import 'dart:math' as math;

import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart' hide Colors;

BodyPart _part(String name, {bool hidden = false}) => BodyPart(
  net: BodyNetKind.organs,
  id: name.hashCode,
  name: name,
  medical: '',
  side: '',
  hidden: hidden,
  along: 0,
  firstFace: 0,
  faces: 0,
  firstPoint: 0,
  points: 0,
);

BodyNet _read(BodyFigure figure, BodyNetKind kind) =>
    BodyNet.read(kind, ByteData.sublistView(File('assets/${figure.letter}_${kind.name}.body').readAsBytesSync()));

/// The body from one side, [near] points of the page for a metre. A part may stand otherwise on its page than in the body, as [stand] says.
class _Look {
  _Look(this.nets, this.turn, this.near, [Matrix3? stand])
    : _to = Matrix3.rotationY(turn) * (stand ?? Matrix3.identity()) as Matrix3;
  final List<BodyNet> nets;
  final double turn, near;
  final Matrix3 _to;
  late final _back = _to.transposed();

  List<BodyHit> sight(Offset p) {
    final from = _back.transformed(Vector3(p.dx / near, -p.dy / near, 3)), way = _back.transformed(Vector3(0, 0, -1));
    return [for (final net in nets) ...net.meet(from, way)]..sort((a, b) => a.$2.compareTo(b.$2));
  }

  Offset onPage(Vector3 place) {
    final p = _to.transformed(place);
    return Offset(p.x * near, -p.y * near);
  }

  double wide(BodyPart p) => math.max(p.size.y, math.max(p.size.x, p.size.z)) * near;
}

void main() {
  group('what a finger means', () {
    final liver = _part('Liver'), gall = _part('Gallbladder'), valve = _part('Valve', hidden: true);
    BodyTouch? touch(Offset at, {double small = 12}) => BodyTouch.find(at, (p) {
      return [
        if ((p - const Offset(8, 0)).distance < small / 2) (gall, 1.0),
        if (p.dx.abs() < 100 && p.dy.abs() < 60) (liver, 2.0),
        if (p.distance < 5) (valve, 3.0),
      ];
    }, wide: (p) => p == gall ? small : 200);

    test('a small part wins over the large one beside it, from close by', () {
      expect(touch(Offset.zero)!.part, gall);
      expect(touch(const Offset(-40, 0))!.part, liver);
    });

    test('what is large enough for a finger is only meant when the finger is on it', () {
      expect(touch(const Offset(-20, 0), small: 40)!.part, liver);
      expect(touch(const Offset(0, 0), small: 40)!.part, gall);
    });

    test('beside the body the nearest part is meant, and far off nothing', () {
      expect(touch(const Offset(112, 0))!.part, liver);
      expect(touch(const Offset(140, 0)), isNull);
    });

    test('what lies behind or in it stands beside it, the hidden ones too', () {
      final t = touch(Offset.zero)!;
      expect(t.here, [liver, valve]);
    });
  });

  for (final figure in BodyFigure.values) {
    test('${figure.name}: a finger reaches every part: it is the one that comes, or it stands beside that one', () {
      final behind = <String>[], lost = <String>[];
      var every = 0;
      for (final layer in BodyLayer.values.skip(1)) {
        final nets = [for (final kind in layer.nets) _read(figure, kind)];
        final net = nets.first;
        for (final part in net.parts) {
          if (part.quiet) continue; // whoever types its name finds it, no finger
          every++;
          // as near as one can go, but at most until the part fills the page
          final near = math.min(400 / part.size.length, 400 / (2 * .015));
          final looks = [for (var q = 0; q < 4; q++) _Look(nets, q * math.pi / 2, near)];
          final faces = [for (var i = 0; i < 24; i++) part.firstFace + (part.faces * (i + .5)) ~/ 24];
          BodyTouch? touch(_Look look, int face, {required bool seen}) {
            final middle = Vector3.zero();
            for (var k = 0; k < 3; k++) {
              final i = net.corners[face * 3 + k] * BodyNet.wide;
              middle.add(Vector3(net.points[i], net.points[i + 1], net.points[i + 2]) / 3);
            }
            final at = look.onPage(middle), first = look.sight(at).where((h) => !h.$1.hidden).firstOrNull;
            return seen && first?.$1 != part ? null : BodyTouch.find(at, look.sight, wide: look.wide);
          }

          if (!part.hidden && faces.any((f) => looks.any((l) => touch(l, f, seen: true)?.part == part))) continue;
          final beside = faces.any((f) {
            return looks.any((l) {
              final t = touch(l, f, seen: false);
              return t != null && [t.part, ...t.here].contains(part);
            });
          });
          (beside ? behind : lost).add('${layer.name}: $part');
        }
      }
      debugPrint('${figure.name}: $every parts, ${behind.length} behind others or in them, lost: ${lost.join('; ')}');
      expect(lost, isEmpty);
    });
  }

  test('on its page a finger reaches the smaller parts of a part, and those that no side shows are marked', () {
    final seenNowhere = <String>[], files = Directory('assets/true').listSync().whereType<File>().toList();
    final stands = {
      for (final figure in BodyFigure.values)
        for (final kind in BodyNetKind.values.skip(2))
          for (final part in _read(figure, kind).parts)
            if (!part.mirrored) '${part.truth}.body': part.stand(1).asRotationMatrix(),
    };
    var every = 0;
    for (final file in files) {
      final net = BodyNet.read(BodyNetKind.organs, ByteData.sublistView(file.readAsBytesSync()));
      final all = net.parts.skip(1).toList(), tall = net.parts.map((p) => p.size.length).fold(0.0, math.max);
      for (final part in all) {
        if (part.hidden || part.faces == 0) continue;
        every++;
        final near = math.min(400 / part.size.length, 400 * 8 / tall);
        final looks = [
          for (var q = 0; q < 8; q++) _Look([net], q * math.pi / 4, near, stands[file.uri.pathSegments.last]),
        ];
        final reached = [for (var i = 0; i < 16; i++) part.firstFace + (part.faces * (i + .5)) ~/ 16].any((face) {
          final i = net.corners[face * 3] * BodyNet.wide;
          final place = Vector3(net.points[i], net.points[i + 1], net.points[i + 2]);
          return looks.any(
            (l) =>
                BodyTouch.find(
                  l.onPage(place),
                  (p) => net.meet(
                    l._back.transformed(Vector3(p.dx / l.near, -p.dy / l.near, 3)),
                    l._back.transformed(Vector3(0, 0, -1)),
                    among: all.where((q) => !q.hidden),
                  ),
                  wide: l.wide,
                )?.part ==
                part,
          );
        });
        if (!reached) seenNowhere.add('${file.uri.pathSegments.last} ${part.name}');
      }
    }
    debugPrint('$every smaller parts, not reached: ${seenNowhere.join('; ')}');
    expect(seenNowhere, isEmpty);
  });
}
