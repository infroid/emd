import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void draw(BodySharpness s, double each, {int pictures = 240, int held = 0}) {
    for (var i = 1; i <= pictures; i++) {
      s.step(each, held: held * i);
    }
  }

  test('a phone that keeps up draws every point, whatever its screen can do', () {
    for (final hertz in [60, 90, 120]) {
      final s = BodySharpness();
      draw(s, 1 / hertz);
      expect(s.moving, 1);
    }
  });

  test('a slow phone draws fewer points while something moves, and never too few', () {
    final s = BodySharpness();
    draw(s, 1 / 30, pictures: 24);
    expect(s.moving, inExclusiveRange(.7, 1));
    draw(s, 1 / 30);
    expect(s.moving, .55);
  });

  test('one long picture is no slow phone', () {
    final s = BodySharpness();
    for (var i = 0; i < 48; i++) {
      s.step(i % 24 == 5 ? .4 : 1 / 60);
    }
    expect(s.moving, 1);
  });

  test('pictures that the graphics chip could not take count too', () {
    final s = BodySharpness();
    for (var i = 0; i < 48; i++) {
      s.step(1 / 60, held: i * 2 ~/ 3);
    }
    expect(s.moving, lessThan(1));
  });
}
