import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart';

import 'whole_body.dart';

BodyNet read(BodyFigure figure, BodyNetKind kind) =>
    BodyNet.read(kind, ByteData.sublistView(File('assets/${figure.letter}_${kind.name}.body').readAsBytesSync()));

/// How many of a hundred triangles are lit as if one saw them from behind: their corners look the other way than they do.
double litFromBehind(BodyNet net) {
  Vector3 at(int corner, int k) {
    final i = net.corners[corner] * BodyNet.wide + k;
    return Vector3(net.points[i], net.points[i + 1], net.points[i + 2]);
  }

  var wrong = 0.0, all = 0.0;
  for (var c = 0; c < net.corners.length; c += 3) {
    final a = at(c, 0), way = (at(c + 1, 0) - a).cross(at(c + 2, 0) - a), size = way.length;
    all += size;
    if (way.dot(at(c, 3) + at(c + 1, 3) + at(c + 2, 3)) < 0) wrong += size;
  }
  return 100 * wrong / all;
}

void main() {
  for (final figure in BodyFigure.values) {
    group('figure ${figure.name}', () {
      final nets = {for (final k in BodyNetKind.values) k: read(figure, k)};
      final truths = <(String, bool), BodyNet>{};
      List<BodyPart> named(BodyNetKind kind, String name) => [
        for (final p in nets[kind]!.parts)
          if (p.name == name) p,
      ];

      test('every file is whole: each corner has a point, each point lies in the body, each part has a name', () {
        for (final MapEntry(key: kind, value: net) in nets.entries) {
          expect(net.corners.every((c) => c < net.count), isTrue, reason: kind.name);
          for (var i = 0; i < net.points.length; i += BodyNet.wide) {
            final x = net.points[i], y = net.points[i + 1], z = net.points[i + 2];
            if (y < -.01 || y > figure.tall + .01 || x.abs() > .5 || z.abs() > .35) fail('${kind.name}: $x $y $z');
          }
          var faces = 0;
          for (final p in net.parts) {
            expect(p.firstFace, faces, reason: '${kind.name}: $p');
            expect(p.name.trim(), isNotEmpty);
            expect(p.size.length, greaterThan(0));
            faces += p.faces;
          }
          expect(faces * 3, net.corners.length);
        }
      });

      test('tells where the neck is, over which the head stays', () {
        final [neck, crown, collar, _] = nets[BodyNetKind.person]!.window;
        expect(crown, closeTo(figure.tall, .002));
        expect(neck, inExclusiveRange(figure.tall * .7, figure.tall * .85));
        expect(
          collar,
          inExclusiveRange(neck - .1, neck - .05),
          reason: 'taken on a cone round the neck, see person.fmat',
        );
      });

      test('every part has a true form, and it lies where the simple one is', () {
        for (final kind in BodyNetKind.values.skip(2)) {
          for (final part in nets[kind]!.parts) {
            final file = File('assets/true/${part.truth}.body');
            expect(file.existsSync(), isTrue, reason: '$kind $part ${part.truth}');
            final lies = part.lies!,
                truth = truths[(part.truth!, part.mirrored)] ??= BodyNet.read(
                  kind,
                  ByteData.sublistView(file.readAsBytesSync()),
                  mirrored: part.mirrored,
                );
            final low = Vector3.all(9), high = Vector3.all(-9), least = Vector3.all(9), most = Vector3.all(-9);
            final stand = part.stand(1).asRotationMatrix();
            for (var i = 0; i < truth.points.length; i += BodyNet.wide) {
              final p = lies.transformed3(Vector3(truth.points[i], truth.points[i + 1], truth.points[i + 2]));
              Vector3.min(low, p, low);
              Vector3.max(high, p, high);
              final turned = stand.transformed(p);
              Vector3.min(least, turned, least);
              Vector3.max(most, turned, most);
            }
            expect(truth.parts.skip(1).length, part.details.length, reason: '$kind $part');
            for (final d in part.details) {
              expect(truth.parts[d.id].faces, greaterThan(0), reason: '$kind $part has nothing to show for $d');
            }
            // the walls of the deep folds of the brain are narrow, and the pale bones beside the clitoris are cut flat, with a sharp edge
            final allowed = const {'Brain': 4, 'Clitoris': 3}[part.name] ?? 2;
            expect(litFromBehind(truth), lessThan(allowed), reason: '$kind $part has dark spots');
            if (part.room case (final middle, final size)?) {
              expect((most - least - size).length, lessThan(.002), reason: '$kind $part stands otherwise on its page');
              expect(((least + most) / 2 - stand.transformed(middle)).length, lessThan(.002), reason: '$kind $part');
            }
            final far = (low + high) / 2 - part.middle, room = part.size.length;
            if ((high - low).length > room * 1.4 + .004) {
              // it comes with a pale neighbour, a head or a bone, and lies within that
              final wide = Vector3.all(.02 + .04 * room), box = Aabb3.minMax(low - wide, high + wide);
              expect(part.room, isNotNull, reason: '$kind $part is too large');
              expect(box.containsAabb3(part.box), isTrue, reason: '$kind $part lies outside of its true form');
              continue;
            }
            expect(
              far.length,
              lessThan(room * (part.room == null ? .2 : .35)),
              reason: '$kind $part lies beside its place',
            );
            // the small bones of the toes are thicker in the simple body, so that one sees them
            expect((high - low).length, greaterThan(room * .7 - .004), reason: '$kind $part');
          }
        }
      });

      test('nothing is missing: every organ, joint, vessel, nerve and node of a full list is there', () {
        final there = {
          for (final net in nets.values)
            for (final p in net.parts) p.name,
        };
        final her = figure.letter == 'f';
        expect({...wholeBody, ...her ? ofWomen : ofMen}.difference(there), isEmpty);
        expect((her ? ofMen : ofWomen).intersection(there), isEmpty);
      });

      test('an outer sex organ never stands on the figure, and no finger meets it', () {
        final net = nets[BodyNetKind.organs]!, quiet = net.parts.where((p) => p.quiet).toList();
        expect({for (final p in quiet) p.name}, (figure.letter == 'f' ? ofWomen : ofMen).intersection(quietOnes));
        for (final p in quiet) {
          expect(p.hidden, isTrue, reason: '$p');
          expect([
            for (final (part, _) in net.meet(p.middle + Vector3(0, 0, 3), Vector3(0, 0, -1))) part.name,
          ], isNot(contains(p.name)));
        }
        for (final MapEntry(key: kind, value: other) in nets.entries.where((e) => e.key != BodyNetKind.organs)) {
          expect(other.parts.where((p) => p.quiet), isEmpty, reason: kind.name);
        }
      });

      test('no name stands twice in a view', () {
        for (final MapEntry(key: kind, value: net) in nets.entries) {
          final seen = <String>{};
          for (final p in net.parts) {
            expect(seen.add('$p ${p.medical}'), isTrue, reason: '${kind.name}: $p');
          }
        }
      });

      test('left is on the left of the person, and what comes in pairs is there twice', () {
        for (final name in ['Thigh bone', 'Shin bone', 'Collarbone', 'Shoulder blade', 'Kneecap']) {
          final both = named(BodyNetKind.bones, name);
          expect({for (final p in both) p.side}, {'Left', 'Right'}, reason: name);
          for (final p in both) {
            expect(p.middle.x > 0, p.side == 'Left', reason: '$p');
          }
        }
        for (final kind in [BodyNetKind.bones, BodyNetKind.muscles]) {
          final net = nets[kind]!;
          for (final p in net.parts.where((p) => p.side.isNotEmpty)) {
            final way = p.side == 'Left' ? 1 : -1;
            var beyond = 0;
            for (var i = p.firstPoint; i < p.firstPoint + p.points; i++) {
              if (net.points[i * BodyNet.wide] * way < -.02) beyond++;
            }
            expect(beyond, 0, reason: '$kind $p has a piece on the other side');
          }
        }
        expect(named(BodyNetKind.organs, 'Heart').single.middle.x, greaterThan(0));
        expect(named(BodyNetKind.organs, 'Liver').single.middle.x, lessThan(0));
        expect(named(BodyNetKind.organs, 'Spleen').single.middle.x, greaterThan(0));
      });

      test('a line of sight meets what lies in front', () {
        final heart = named(BodyNetKind.organs, 'Heart').single;
        final hit = nets[BodyNetKind.organs]!.meet(Vector3(heart.middle.x, heart.middle.y, 3), Vector3(0, 0, -1));
        expect([for (final (part, _) in hit) part.name], containsAll(['Heart', 'Heart valves', 'Heart sac']));
        expect(hit.first.$2, inExclusiveRange(2.5, 3.2));
        expect(
          [for (final (_, far) in hit) far],
          [for (final (_, far) in hit) far]..sort(),
          reason: 'the nearest first',
        );
        expect(nets[BodyNetKind.organs]!.meet(Vector3(.6, 1, 3), Vector3(0, 0, -1)), isEmpty);
      });

      test('the skull takes the jaw and the teeth along', () {
        final bones = nets[BodyNetKind.bones]!, skull = named(BodyNetKind.bones, 'Skull').single;
        final jaw = named(BodyNetKind.bones, 'Jaw').single;
        expect(jaw.id, inInclusiveRange(skull.id + 1, skull.id + skull.along));
        final (points, corners) = bones.alone(skull);
        expect(corners.every((c) => c < points.length ~/ BodyNet.wide), isTrue);
        expect(corners.length, greaterThan(skull.faces * 3));
      });
    });
  }

  test('the app takes every file along', () {
    final listed = File('pubspec.yaml').readAsStringSync();
    for (final file in Directory('assets').listSync().whereType<File>().where((f) => !f.path.endsWith('.fmat'))) {
      expect(listed, contains('- ${file.path}\n'));
    }
  });

  test('some parts stay out of the way until someone asks for them, and the view stays as it was', () {
    for (final (figure, own) in [
      (BodyFigure.one, {'Womb and ovaries'}),
      (BodyFigure.two, {'Prostate and seed glands'}),
    ]) {
      final net = read(figure, BodyNetKind.organs), away = net.parts.where((p) => p.hidden);
      expect(
        {
          for (final p in net.parts)
            if (!p.hidden) p.name,
        },
        {...shownOrgans, ...own},
      );
      expect(net.shown, away.map((p) => p.firstFace).reduce(min) * 3, reason: 'they come last');
    }
  });
}
