import 'dart:io';
import 'dart:typed_data';

import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math.dart';

BodyNet read(BodyFigure figure, BodyNetKind kind) =>
    BodyNet.read(kind, ByteData.sublistView(File('assets/${figure.letter}_${kind.name}.body').readAsBytesSync()));

void main() {
  for (final figure in BodyFigure.values) {
    group('figure ${figure.name}', () {
      final nets = {for (final k in BodyNetKind.values) k: read(figure, k)};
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

      test('tells where the skin clears: hips, shoulders, neck and eyes, from low to high', () {
        final [hips, side, shoulders, neck, eyes, front] = nets[BodyNetKind.person]!.window;
        expect([
          0,
          hips,
          shoulders,
          neck,
          eyes,
          figure.tall,
        ], orderedEquals([0, hips, shoulders, neck, eyes, figure.tall]..sort()));
        expect(side, inExclusiveRange(.1, .2));
        expect(front, inExclusiveRange(.1, .3));
      });

      test('has all its organs', () {
        final there = {for (final p in nets[BodyNetKind.organs]!.parts) p.name};
        expect(
          there,
          containsAll([
            'Brain',
            'Eyes',
            'Ears',
            'Mouth and tongue',
            'Saliva glands',
            'Tonsils',
            'Voice box',
            'Thyroid',
            'Windpipe', //
            'Lungs', 'Heart', 'Thymus', 'Food pipe', 'Stomach', 'Liver', 'Gallbladder', 'Pancreas', 'Spleen',
            'Small bowel', 'Large bowel', 'Kidneys', 'Adrenal glands', 'Urine pipes', 'Bladder',
            if (figure.letter == 'f') 'Womb and ovaries' else 'Prostate and seed glands',
          ]),
        );
      });

      test('left is on the left of the person, and what comes in pairs is there twice', () {
        for (final name in ['Thigh bone', 'Shin bone', 'Collarbone', 'Shoulder blade', 'Kneecap']) {
          final both = named(BodyNetKind.bones, name);
          expect({for (final p in both) p.side}, {'Left', 'Right'}, reason: name);
          for (final p in both) {
            expect(p.middle.x > 0, p.side == 'Left', reason: '$p');
          }
        }
        expect(named(BodyNetKind.organs, 'Heart').single.middle.x, greaterThan(0));
        expect(named(BodyNetKind.organs, 'Liver').single.middle.x, lessThan(0));
        expect(named(BodyNetKind.organs, 'Spleen').single.middle.x, greaterThan(0));
      });

      test('a line of sight meets what lies in front', () {
        final heart = named(BodyNetKind.organs, 'Heart').single;
        final hit = nets[BodyNetKind.organs]!.meet(Vector3(heart.middle.x, heart.middle.y, 3), Vector3(0, 0, -1));
        expect(hit?.$1.name, anyOf('Heart', 'Lungs'));
        expect(hit!.$2, inExclusiveRange(2.5, 3.2));
        expect(nets[BodyNetKind.organs]!.meet(Vector3(.6, 1, 3), Vector3(0, 0, -1)), isNull);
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

  test('only she has the milk glands, and they stay out of the way until someone asks for them', () {
    final hers = read(BodyFigure.one, BodyNetKind.organs), his = read(BodyFigure.two, BodyNetKind.organs);
    final glands = hers.parts.singleWhere((p) => p.name == 'Milk glands');
    expect(glands.hidden, isTrue);
    expect(hers.shown, glands.firstFace * 3);
    expect(his.parts.where((p) => p.name == 'Milk glands'), isEmpty);
  });
}
