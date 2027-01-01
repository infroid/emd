import 'dart:io';
import 'dart:typed_data';

import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_data/emd_data.dart' show BodyPartId;
import 'package:emd_patient/features/records/body_places.dart';
import 'package:emd_patient/features/records/widgets/piece_words.dart';
import 'package:flutter_test/flutter_test.dart';

List<Piece> _read(BodyFigure figure, BodyNetKind kind) {
  final file = File('../../packages/emd_body3d/assets/${figure.letter}_${kind.name}.body');
  return BodyNet.read(kind, ByteData.sublistView(file.readAsBytesSync())).parts;
}

void main() {
  final bodies = {
    for (final figure in BodyFigure.values)
      figure: {
        for (final view in BodyLayer.values.where((v) => v.nets.isNotEmpty)) view: _read(figure, view.nets.first),
      },
  };

  test('every part of the records has a place in both bodies, and the place leads back to it', () {
    expect(bodyPlaces.keys.toSet(), BodyPartId.values.toSet());
    for (final MapEntry(key: id, value: place) in bodyPlaces.entries) {
      for (final views in bodies.values) {
        final piece = views[place.layer]!.where(place.isOf).firstOrNull;
        expect(piece, isNotNull, reason: '$id');
        // the heart in the view of the vessels is still the heart
        if (id != BodyPartId.circulation) expect(healthOf(piece!.net, piece.name), id, reason: '$id');
      }
    }
  });

  test('a piece is found by its name and its side alone', () {
    for (final views in bodies.values) {
      for (final MapEntry(key: view, value: pieces) in views.entries) {
        final names = [for (final p in pieces) '$p'];
        expect(
          {
            for (final n in names)
              if (names.where((m) => m == n).length > 1) n,
          },
          isEmpty,
          reason: view.name,
        );
      }
    }
  });

  test('every piece and every detail has a Hindi name, and no two share one', () {
    final names = {
      for (final views in bodies.values)
        for (final pieces in views.values)
          for (final p in pieces) ...[p.name, for (final d in p.details) d.name],
    };
    expect(names.difference(namesHi.keys.toSet()), isEmpty);
    expect(namesHi.keys.toSet().difference(names), isEmpty, reason: 'a name nobody uses any more');
    expect(namesHi.values.toSet(), hasLength(namesHi.length));
  });

  test('a search finds pieces by the plain, the medical and the Hindi name', () {
    final all = everyPiece((view) => bodies[BodyFigure.one]![view]!);
    String first(String typed) => '${matching(all, typed).first.$2}';
    expect(first('thigh bone left'), 'Thigh bone, left');
    expect(first('femur'), startsWith('Thigh bone'));
    expect(first('तिल्ली'), 'Spleen');
    expect(
      all.where((f) => f.$2.name == 'Heart' && f.$3 == null),
      hasLength(1),
      reason: 'it stands in two views and once in the list',
    );
    final chamber = matching(all, 'left ventricle').first;
    expect((chamber.$2.name, chamber.$3?.name), ('Heart', 'Left main chamber'), reason: 'a detail is found too');
    expect(matching(all, 'बायाँ मुख्य कक्ष'), isNotEmpty);
    expect(matching(all, 'xyz'), isEmpty);
    expect(matching(all, ' '), isEmpty);
  });

  test('an outer sex organ is found by its name, and by nothing else', () {
    for (final (figure, names) in [
      (BodyFigure.one, const ['vulva', 'clitoris', 'outer lips', 'labia majora', 'भग']),
      (BodyFigure.two, const ['penis', 'Scrotum', 'testicle', 'glans penis', 'लिंग']),
    ]) {
      final all = everyPiece((view) => bodies[figure]![view]!),
          quiet = {
            for (final f in all)
              if (f.$2.quiet) f.$2.name,
          };
      for (final name in names) {
        expect(quiet, contains(matching(all, name).firstOrNull?.$2.name), reason: name);
      }
      for (final other in ['o', 'pe', 'cl', 'left', 'skin', 'urine', 'opening', 'body', 'गुर्दे']) {
        final first = matching(all, other).take(5);
        expect(
          [
            for (final f in first)
              if (f.$2.quiet) f.$2.name,
          ],
          isEmpty,
          reason: '$figure $other',
        );
      }
    }
  });
}
