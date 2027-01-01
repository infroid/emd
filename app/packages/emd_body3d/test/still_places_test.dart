import 'dart:io';
import 'dart:typed_data';

import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_body3d/src/still_places.dart';
import 'package:flutter_test/flutter_test.dart';

/// `--dart-define=WRITE=true` writes the rooms anew, after the nets have changed. The pictures are then made anew too, see the README.
const _write = bool.fromEnvironment('WRITE');

void main() {
  test('the marks on the still pictures lie where the parts lie in the body', () {
    const path = 'lib/src/still_places.dart';
    var code = File(path).readAsStringSync();
    for (final MapEntry(key: figure, value: places) in stillPlaces.entries) {
      final from = code.indexOf('BodyFigure.${figure.name}: {');
      for (final MapEntry(key: place, value: room) in places.entries) {
        final kind = place.layer.nets.first, file = File('assets/${figure.letter}_${kind.name}.body');
        final box = BodyNet.read(kind, ByteData.sublistView(file.readAsBytesSync())).parts.firstWhere(place.isOf).box;
        String m(double x) => x.toStringAsFixed(3);
        final now = '(left: ${m(box.min.x)}, top: ${m(box.max.y)}, right: ${m(box.max.x)}, bottom: ${m(box.min.y)})';
        if (_write) {
          final side = place.side.isEmpty ? '' : ", '${place.side}'";
          final key = "BodyPlace(BodyLayer.${place.layer.name}, '${place.name}'$side): ", at = code.indexOf(key, from);
          final value = at + key.length;
          code = code.replaceRange(value, code.indexOf(')', value) + 1, now);
        } else {
          expect(
            '(left: ${m(room.left)}, top: ${m(room.top)}, right: ${m(room.right)}, bottom: ${m(room.bottom)})',
            now,
            reason: '$place',
          );
        }
      }
    }
    if (_write) File(path).writeAsStringSync(code);
  });

  test('there is a picture of every view of every figure, large and for its key', () {
    for (final figure in BodyFigure.values) {
      for (final view in BodyLayer.values) {
        for (final folder in ['stills', 'views']) {
          expect(
            File('assets/$folder/${figure.letter}_${view.name}.webp').existsSync(),
            isTrue,
            reason: '$folder $view',
          );
        }
      }
    }
  });
}
