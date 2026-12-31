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

  test('every piece has a Hindi name, and no two pieces share one', () {
    final names = {
      for (final views in bodies.values)
        for (final pieces in views.values)
          for (final p in pieces) p.name,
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
    expect(all.where((f) => f.$2.name == 'Heart'), hasLength(1), reason: 'it stands in two views and once in the list');
    expect(matching(all, 'xyz'), isEmpty);
    expect(matching(all, ' '), isEmpty);
  });
}
