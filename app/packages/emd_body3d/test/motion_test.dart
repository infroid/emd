import 'dart:math' as math;

import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets time pass as on a phone that draws 60 pictures a second.
void pass(BodyMotion m, double seconds) {
  for (var t = 0.0; t < seconds; t += 1 / 60) {
    m.step(1 / 60);
  }
}

BodyMotion body({Pulse pulse = const Pulse.none(), bool reduced = false}) =>
    BodyMotion(pulse: pulse, reduced: reduced)..room(figure: BodyFigure.one, shape: .6, covered: 0);

void main() {
  test('a part comes out and goes back to its place, and then nothing moves', () {
    final m = body()..show(BodyPart.heart);
    pass(m, 3);
    expect(m.out[BodyPart.heart]!.value, 1);
    expect(m.quiet(BodyPart.lungs), 1);
    expect(m.quiet(BodyPart.heart), 0);
    expect(m.atRest, isTrue);
    m.back();
    pass(m, 3);
    expect(m.out[BodyPart.heart]!.value, 0);
    expect(m.isOpen, isTrue, reason: 'Back from a part leads to the open body, not out of it');
    expect(m.atRest, isTrue);
  });

  test('a movement can be turned round at any moment, without a jump', () {
    final m = body()..show(BodyPart.lungs);
    pass(m, .2);
    final heart = m.out[BodyPart.lungs]!, half = heart.value;
    expect(half, inExclusiveRange(.1, .95));
    m.back();
    expect(heart.value, half);
    m.step(1 / 60);
    expect((heart.value - half).abs(), lessThan(.12));
    pass(m, 3);
    expect(heart.value, 0);
  });

  test('another part changes places with the one that is out', () {
    final m = body()..show(BodyPart.heart);
    pass(m, 2);
    m.show(BodyPart.lungs);
    pass(m, 3);
    expect(m.shown, BodyPart.lungs);
    expect(m.out[BodyPart.heart]!.value, 0);
    expect(m.out[BodyPart.lungs]!.value, 1);
  });

  test('no picture is ever more than a small step from the last, also on a slow phone', () {
    final m = body()..show(BodyPart.heart);
    var last = 0.0, most = 0.0;
    for (var i = 0; i < 90; i++) {
      m.step(1 / 30);
      final now = m.out[BodyPart.heart]!.value;
      most = math.max(most, (now - last).abs());
      last = now;
    }
    expect(most, lessThan(.14));
  });

  test('the body follows the finger and settles on front, side or back when it is close', () {
    final m = body()
      ..grab()
      ..drag(.24);
    expect(m.turn.value, closeTo(.24 * 2 * math.pi, 1e-9), reason: 'it lies under the finger, not behind it');
    m.release(0);
    pass(m, 3);
    expect(m.turn.value, closeTo(math.pi / 2, 1e-9));
    m
      ..grab()
      ..drag(.12)
      ..release(0);
    pass(m, 3);
    expect(m.turn.value, closeTo(math.pi / 2 + .12 * 2 * math.pi, 1e-9), reason: 'far from a side it stays');
  });

  test('a finger can catch the body while it turns', () {
    final m = body()
      ..grab()
      ..release(2);
    pass(m, .1);
    final at = m.turn.value;
    m.grab();
    pass(m, .5);
    expect(m.turn.value, at);
  });

  test('it says when everything has arrived, once', () {
    final m = body(pulse: const Pulse(72, when: 'today'))..show(BodyPart.heart);
    var told = 0;
    m.addListener(() => told++);
    pass(m, 4);
    expect(told, 1);
    expect(m.atRest, isFalse, reason: 'the heart beats on');
    expect(m.travelling, isFalse);
  });

  test('with less movement everything is at its goal at once', () {
    final m = body(reduced: true)
      ..show(BodyPart.brain)
      ..step(1 / 60);
    expect(m.out[BodyPart.brain]!.value, 1);
    expect(m.atRest, isTrue);
  });

  group('the heart', () {
    double most(Heartbeat h) {
      var most = 0.0;
      for (var t = 0.0; t < 4; t += 1 / 60) {
        h.step(1 / 60);
        most = math.max(most, math.max(h.upper, h.lower));
      }
      return most;
    }

    test('stays still when nobody measured a pulse, or when it cannot be right', () {
      for (final bpm in [null, 0.0, 12.0, 400.0]) {
        expect(most(Heartbeat(bpm: bpm)), 0, reason: '$bpm');
      }
    });

    test('beats as often as it was measured', () {
      for (final bpm in [48.0, 72.0, 150.0, 210.0]) {
        final h = Heartbeat(bpm: bpm);
        var beats = 0, before = false;
        for (var t = 0.0; t < 60; t += 1 / 120) {
          h.step(1 / 120);
          final now = h.lower > .5;
          if (now && !before) beats++;
          before = now;
        }
        expect(beats, closeTo(bpm, 1), reason: '$bpm');
      }
    });

    test('draws its upper rooms together before the lower ones', () {
      final h = Heartbeat(bpm: 60);
      var upper = 0.0, lower = 0.0, topUpper = 0.0, topLower = 0.0;
      for (var t = 0.0; t < 1; t += 1 / 240) {
        h.step(1 / 240);
        if (h.upper > topUpper) (topUpper, upper) = (h.upper, t);
        if (h.lower > topLower) (topLower, lower) = (h.lower, t);
      }
      expect(upper, lessThan(lower));
    });
  });
}
