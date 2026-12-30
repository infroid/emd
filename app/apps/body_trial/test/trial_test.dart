import 'package:emd_body_trial/src/frame_meter.dart';
import 'package:emd_body_trial/src/phone.dart';
import 'package:emd_body_trial/src/result.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pictures at an even pace.
List<Shot> even(int count, double every, {int from = 0, double at = 0, double work = 5}) => [
  for (var i = 0; i < count; i++)
    Shot(from + i, start: at + i * every, end: at + i * every + 10, work: work, section: 'Bones'),
];

TrialResult result(List<Shot> shots) => TrialResult(
  shots: shots,
  first: const Duration(milliseconds: 640),
  phone: const Phone(name: 'A phone', system: 'Android 16', memory: 210, heat: 0),
  played: const Duration(minutes: 3, seconds: 4),
  rate: 90,
  heatBefore: 0,
);

void main() {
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

  test('the text holds what was measured in each view, and nothing about the person', () {
    final text = result(even(9000, 16.7)).text;
    expect(text, contains('A phone, Android 16, screen 90 a second'));
    expect(text, contains('First picture 640 ms'));
    expect(text, contains('  Bones: 100.0'));
    expect(text, contains('Played 3:04'));
  });
}
