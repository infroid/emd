import 'dart:math' as math;

import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets time pass as on a phone that draws 60 pictures a second.
void pass(BodyMotion m, double seconds) {
  for (var t = 0.0; t < seconds; t += 1 / 60) {
    m.step(1 / 60);
  }
}

BodyPart part(String name, {BodyNetKind net = BodyNetKind.organs, double high = 1.3, double size = .1}) =>
    BodyPart(
        net: net,
        id: name.hashCode,
        name: name,
        medical: name,
        side: '',
        hidden: false,
        along: 0,
        firstFace: 0,
        faces: 1,
        firstPoint: 0,
        points: 3,
      )
      ..box.min.setValues(-.05, high - size / 2, 0)
      ..box.max.setValues(.05, high + size / 2, .1);

final heart = part('Heart'),
    lungs = part('Lungs'),
    nerve = part('Sciatic nerve', net: BodyNetKind.nerves, high: .6, size: .8);

BodyMotion body({Pulse pulse = const Pulse.none(), bool reduced = false}) =>
    BodyMotion(pulse: pulse, reduced: reduced)..room(figure: BodyFigure.one, shape: .6, covered: 0);

void main() {
  group('one view turns into the next', () {
    test('a line runs through the body once, over it stands the new view', () {
      final m = body()..see(BodyLayer.bones);
      expect((m.layer, m.over, m.under), (BodyLayer.bones, BodyLayer.bones, BodyLayer.skin));
      pass(m, .3);
      expect(m.sweep.value, inExclusiveRange(.05, .95));
      pass(m, 3);
      expect((m.over, m.under, m.atRest), (BodyLayer.bones, BodyLayer.bones, true));
    });

    test('the line turns round where it is when the person goes back', () {
      final m = body()..see(BodyLayer.organs);
      pass(m, .35);
      final at = m.sweep.value;
      m.see(BodyLayer.skin);
      expect((m.layer, m.over, m.under), (BodyLayer.skin, BodyLayer.organs, BodyLayer.skin));
      expect(m.sweep.value, at, reason: 'no jump');
      pass(m, 3);
      expect((m.over, m.under, m.atRest), (BodyLayer.skin, BodyLayer.skin, true));
      m.see(BodyLayer.nerves);
      pass(m, .3);
      expect((m.over, m.under), (BodyLayer.nerves, BodyLayer.skin), reason: 'it starts from what stands there now');
    });

    test('a third view waits until the line has arrived, and only the last one asked for comes', () {
      final m = body()..see(BodyLayer.organs);
      pass(m, .3);
      m
        ..see(BodyLayer.bones)
        ..see(BodyLayer.nerves);
      expect(m.layer, BodyLayer.nerves);
      expect((m.over, m.under), (BodyLayer.organs, BodyLayer.skin));
      final seen = <BodyLayer>{};
      for (var i = 0; i < 400; i++) {
        m.step(1 / 60);
        seen.add(m.over);
      }
      expect(seen, {BodyLayer.organs, BodyLayer.nerves});
      expect(m.atRest, isTrue);
    });

    test('a view whose files are still being read is chosen at once and comes when they are there', () {
      final there = {BodyLayer.skin};
      final m = body()
        ..has = there.contains
        ..see(BodyLayer.muscles);
      pass(m, 1);
      expect((m.layer, m.over), (BodyLayer.muscles, BodyLayer.skin));
      there.add(BodyLayer.muscles);
      m.arrived();
      pass(m, 3);
      expect(m.over, BodyLayer.muscles);
    });
  });

  test('a part comes out and goes back to its place, and then nothing moves', () {
    final m = body()
      ..see(BodyLayer.organs)
      ..show(heart);
    pass(m, 3);
    expect((m.out[heart]!.value, m.alone.value, m.atRest), (1.0, 1.0, true));
    m.back();
    expect(m.shown, isNull);
    pass(m, 3);
    expect(m.out, isEmpty);
    expect(m.layer, BodyLayer.organs, reason: 'Back from a part leads to the same view, not out of it');
    expect((m.alone.value, m.atRest), (0.0, true));
    m.back();
    expect(m.layer, BodyLayer.skin);
  });

  test('a movement can be turned round at any moment, without a jump', () {
    final m = body()..show(lungs);
    pass(m, .2);
    final out = m.out[lungs]!, half = out.value;
    expect(half, inExclusiveRange(.1, .95));
    m.back();
    expect(out.value, half);
    m.step(1 / 60);
    expect((out.value - half).abs(), lessThan(.12));
    pass(m, 3);
    expect(m.out, isEmpty);
  });

  test('another part waits until the one that is out goes home, and never more than two are on their way', () {
    final m = body()..show(heart);
    pass(m, 2);
    m
      ..show(lungs)
      ..step(1 / 60);
    expect(m.out.keys, [heart], reason: 'the heart leaves first');
    for (final next in [lungs, heart, part('Liver'), part('Spleen'), lungs]) {
      m.show(next);
      expect(m.out.length, lessThanOrEqualTo(2));
      pass(m, .1);
    }
    pass(m, 3);
    expect(m.shown, lungs);
    expect(m.out.keys, [lungs]);
    expect(m.alone.value, 1);
  });

  group('the simple part turns into the true one', () {
    test('once it is out and its file has been read, and it goes home as it came', () {
      final read = <BodyPart>{};
      final m = body()
        ..knows = read.contains
        ..show(heart);
      pass(m, 3);
      expect((m.truth.isEmpty, m.atRest), (true, true), reason: 'the file is still being read, so it stays simple');
      read.add(heart);
      m.arrived();
      pass(m, .3);
      expect(m.truth[heart]!.value, inExclusiveRange(.05, .95));
      pass(m, 3);
      expect((m.truth[heart]!.value, m.atRest), (1.0, true));

      m.back();
      while (m.truth[heart]!.value > .3) {
        expect(m.out[heart]!.value, closeTo(1, .01), reason: 'it does not leave before it is simple again');
        m.step(1 / 60);
      }
      pass(m, 3);
      expect((m.out.isEmpty, m.truth.isEmpty, m.alone.value), (true, true, 0.0));
    });

    test('and back again halfway, without a jump', () {
      final m = body()
        ..knows = ((_) => true)
        ..show(heart);
      while ((m.truth[heart]?.value ?? 0) < .5) {
        m.step(1 / 60);
      }
      final at = m.truth[heart]!.value;
      m.back();
      expect(m.truth[heart]!.value, at);
      m
        ..step(1 / 60)
        ..show(heart);
      pass(m, 3);
      expect((m.truth[heart]!.value, m.out[heart]!.value), (1.0, 1.0));
    });
  });

  test('two fingers go nearer and never further away than the whole body', () {
    final m = body();
    pass(m, 1);
    final whole = m.seenHalf;
    m.pinch(nearer: .5);
    expect((m.seenHalf, m.isNear), (whole, false));
    m.pinch(nearer: 3, up: .4);
    expect(m.seenHalf, closeTo(whole / 3, 1e-9));
    m.pinch(up: 9);
    expect(m.seenAt, lessThan(BodyFigure.one.tall), reason: 'one does not lose the body');
    m.back();
    pass(m, 3);
    expect((m.seenHalf, m.isNear, m.across), (whole, false, 0));
  });

  group('from near', () {
    test('what lies under the fingers stays there while they go nearer', () {
      final m = body();
      pass(m, 1);
      const right = .2, up = .3; // from the middle of the page to the fingers, in metres
      final (x, y) = (m.across + right, m.seenAt + up);
      for (var i = 0; i < 12; i++) {
        final small = 1 / m.near.value;
        m.pinch(nearer: 1.2, at: (right * small, up * small));
      }
      final small = 1 / m.near.value;
      expect(small, lessThan(.13));
      expect(m.across + right * small, closeTo(x, 1e-9));
      expect(m.seenAt + up * small, closeTo(y, 1e-9));
    });

    test('the smallest bone becomes as large as a finger', () {
      final m = body();
      pass(m, 1);
      m.pinch(nearer: 1000);
      const page = 400.0; // points from top to bottom
      expect(.0033 * page / (2 * m.seenHalf), greaterThan(40), reason: 'the stirrup bone of the ear is 3.3 mm high');
      expect(m.canGoCloser, isFalse);
    });

    test('the body turns round what one looks at, and stays as it was turned', () {
      final m = body();
      pass(m, 1);
      m
        ..grab()
        ..turnRound(.08)
        ..pinch(nearer: 6, at: (.2, .1));
      final x = m.across;
      m
        ..grab()
        ..drag(.1);
      // the place is .08 in front of the middle and x to the left: after the turn it is still what the page looks at
      expect(m.across, closeTo(x * math.cos(.2 * math.pi) + .08 * math.sin(.2 * math.pi), 1e-9));
      m.release(0);
      pass(m, 3);
      expect(m.turn.value, closeTo(.2 * math.pi, .01));
      m.back();
      pass(m, 3);
      expect((m.turn.value, m.across), (0, 0), reason: 'the whole body stands straight again');
    });

    test('two keys do the same for one hand', () {
      final m = body();
      pass(m, 1);
      var steps = 0;
      while (m.canGoCloser && steps < 20) {
        m.closer(nearer: true);
        pass(m, 1);
        steps++;
      }
      expect(steps, inInclusiveRange(3, 7));
      while (m.isNear) {
        m.closer(nearer: false);
        pass(m, 1);
      }
      pass(m, 2);
      expect(m.near.value, 1);
    });
  });

  test('no picture is ever more than a small step from the last, also on a slow phone', () {
    final m = body()..show(heart);
    var last = 0.0, most = 0.0;
    for (var i = 0; i < 90; i++) {
      m.step(1 / 30);
      final now = m.out[heart]!.value;
      most = math.max(most, (now - last).abs());
      last = now;
    }
    expect(most, lessThan(.14));
  });

  test('the body follows the finger and always comes to rest on the front, a side or the back', () {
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
    expect(
      m.turn.value,
      closeTo(math.pi / 2, 1e-9),
      reason: 'less than half the way to the back: it stays on the side',
    );
    m
      ..grab()
      ..drag(.14)
      ..release(0);
    pass(m, 3);
    expect(m.turn.value, closeTo(math.pi, 1e-9));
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
    final m = body(pulse: const Pulse(72))..show(heart);
    var told = 0;
    m.addListener(() => told++);
    pass(m, 4);
    expect(told, 1);
    expect(m.atRest, isFalse, reason: 'the heart beats on');
    expect(m.travelling, isFalse);
  });

  test('with less movement everything is at its goal at once', () {
    final m = body(reduced: true)
      ..see(BodyLayer.organs)
      ..show(heart)
      ..step(1 / 60);
    expect(m.out[heart]!.value, 1);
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

  group('a part can be asked for before the body has been read', () {
    const place = BodyPlace(BodyLayer.nerves, 'Sciatic nerve');

    test('it comes out as soon as its view is there', () {
      var read = false;
      final m = body()
        ..has = ((view) => read)
        ..partsOf = ((view) => read && view == BodyLayer.nerves ? [nerve] : const []);
      m.ask(place);
      pass(m, 1);
      expect((m.layer, m.shown, m.asked), (BodyLayer.nerves, null, place));
      read = true;
      m.arrived();
      expect((m.shown, m.asked), (nerve, null));
      pass(m, 3);
      expect(m.out[nerve]!.value, closeTo(1, .01));
    });

    test('Back takes the wish back and stays in the view', () {
      final m = body()
        ..partsOf = ((_) => const [])
        ..ask(place)
        ..back();
      expect((m.asked, m.shown, m.layer), (null, null, BodyLayer.nerves));
    });
  });

  group('a smaller part of the one that is out', () {
    const chamber = BodyDetail(1, 'Left main chamber', 'Left ventricle'),
        valve = BodyDetail(2, 'Valve', 'Mitral valve');

    test('is lit, and the one before it goes out', () {
      final m = body()
        ..show(heart)
        ..pick(chamber);
      pass(m, 2);
      expect(m.detail, chamber);
      expect(m.lit[1]!.value, closeTo(1, .02));
      m.pick(valve);
      pass(m, 3);
      expect(m.lit.keys, [2], reason: 'nothing is kept that is dark again');
    });

    test('Back puts out its light first, then the part goes home', () {
      final m = body()
        ..show(heart)
        ..pick(chamber)
        ..back();
      expect((m.detail, m.shown), (null, heart));
      m.back();
      expect(m.shown, null);
    });

    test('is turned to the eye and brought near when it was chosen by its name', () {
      BodySight? sight(BodyPart p, BodyDetail d) =>
          (turn: math.pi / 2, nearer: 3.0, at: (left: .0, up: .02, front: .0));
      final m = body()
        ..knows = ((_) => true)
        ..sight = sight
        ..show(heart);
      pass(m, 3);
      m.pick(chamber, find: true);
      pass(m, 4);
      expect(m.turn.value, closeTo(math.pi / 2, .02));
      expect(m.near.value, closeTo(3, .05));
      m.pick(null);
      pass(m, 4);
      expect(m.near.value, closeTo(1, .02), reason: 'the whole part again');
    });

    test('can be asked for before anything has been read', () {
      final whole = BodyPart(
        net: BodyNetKind.organs,
        id: 9,
        name: 'Heart',
        medical: 'Heart',
        side: '',
        hidden: false,
        along: 0, //
        firstFace: 0,
        faces: 1,
        firstPoint: 0,
        points: 3,
        details: const [chamber, valve],
      )..box.max.setValues(.1, .1, .1);
      final m = body()
        ..partsOf = ((_) => [whole])
        ..ask(const BodyPlace(BodyLayer.organs, 'Heart', '', 'Valve'))
        ..arrived();
      expect((m.shown, m.detail), (whole, valve));
    });
  });
}
