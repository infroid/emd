import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_body_trial/src/frame_meter.dart';
import 'package:emd_body_trial/src/phone.dart';
import 'package:emd_body_trial/src/result.dart';
import 'package:emd_body_trial/src/steps.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pictures at an even pace.
List<Shot> even(int count, double every, {int from = 0, double at = 0, double work = 5}) => [
  for (var i = 0; i < count; i++)
    Shot(from + i, start: at + i * every, end: at + i * every + 10, work: work, section: 'Turn'),
];

TrialResult result(List<Shot> shots, {Map<TrialStep, Feel> feels = const {}}) => TrialResult(
  shots: shots,
  first: const Duration(milliseconds: 640),
  feels: feels,
  phone: const Phone(name: 'A phone', system: 'Android 16', memory: 210, heat: 0),
  played: const Duration(minutes: 3, seconds: 4),
  rate: 90,
  heatBefore: 0,
);

void main() {
  void pass(BodyMotion m, [double seconds = 3]) {
    for (var t = 0.0; t < seconds; t += 1 / 60) {
      m.step(1 / 60);
    }
  }

  test('leads through the five movements, each one asked for only once it has been made', () {
    final m = BodyMotion()..room(figure: BodyFigure.one, shape: .6, covered: 0), t = Trial(m);
    expect(t.step, TrialStep.turn);
    m
      ..grab()
      ..drag(.5)
      ..release(0);
    t.turned();
    pass(m);
    expect(t.done, isTrue);
    t.feel(Feel.right);
    expect((t.step, t.done), (TrialStep.inside, false));
    m.openUp(true);
    expect(t.done, isFalse, reason: 'the key was pressed, the body has not arrived');
    pass(m);
    expect(t.done, isTrue);
    t.feel(Feel.tooFast);
    m.show(BodyPart.heart);
    pass(m);
    t.feel(Feel.right);
    m.back();
    pass(m);
    t.feel(Feel.confusing);
    m.show(BodyPart.lungs);
    pass(m);
    t.look();
    expect(t.done, isFalse, reason: 'the lungs are still to be turned');
    m
      ..grab()
      ..drag(.2)
      ..release(0);
    t.turned();
    pass(m);
    t.feel(Feel.stuck);
    expect(t.step, isNull);
    expect(t.feels.values, [Feel.right, Feel.tooFast, Feel.right, Feel.confusing, Feel.stuck]);
  });

  test('who cannot take the heart out is not asked to put it back', () {
    final t = Trial(BodyMotion());
    for (var i = 0; i < 3; i++) {
      t.feel(Feel.stuck);
    }
    expect(t.step, TrialStep.lungs);
    expect(t.feels[TrialStep.back], Feel.stuck);
  });

  test('60 and 90 pictures a second are smooth, 30 are not', () {
    expect(Pace.of(even(300, 1000 / 60)).smooth, 100);
    expect(Pace.of(even(300, 1000 / 90)).smooth, 100);
    expect(Pace.of(even(300, 1000 / 30)).smooth, 0);
  });

  test('a rest between two movements is no freeze, a gap within one is', () {
    final rest = [...even(100, 16.7), ...even(100, 16.7, from: 150, at: 9000)];
    expect(Pace.of(rest).longest, closeTo(16.7, .01));
    final gap = [...even(100, 16.7), ...even(100, 16.7, from: 100, at: 1750)];
    expect(Pace.of(gap).longest, greaterThan(90));
  });

  test('a picture that was only shown again is not a new one', () {
    final shots = [
      for (final s in even(200, 1000 / 60))
        Shot(s.number, start: s.start, end: s.end, work: s.work, section: s.section, held: s.number.isOdd),
    ];
    expect(Pace.of(shots).smooth, 0);
  });

  test('it notices that a phone gets slower, and says nothing after a short trial', () {
    expect(result(even(600, 16.7)).staysFast, isNull);
    expect(result(even(9000, 16.7)).staysFast, isTrue);
    expect(result([...even(6000, 16.7), ...even(3000, 34, from: 6000, at: 100300)]).staysFast, isFalse);
  });

  test('the text holds what was measured and what was felt, and nothing about the person', () {
    final text = result(even(9000, 16.7), feels: {TrialStep.heart: Feel.tooFast}).text;
    expect(text, contains('A phone, Android 16, screen 90 a second'));
    expect(text, contains('First picture 640 ms'));
    expect(text, contains('Heart comes out: too fast'));
    expect(text, contains('Lungs: not asked'));
    expect(text, contains('Played 3:04'));
  });
}
