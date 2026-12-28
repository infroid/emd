import 'package:emd_core/emd_core.dart';
import 'package:test/test.dart';

final now = DateTime.utc(2026, 6, 12, 7, 35);
MeasureNow state(String id, List<(int, num, num?)> daysAgo, {Target? target, bool asked = false}) => MeasureNow(
  measure: measureOf(id),
  now: now,
  target: target,
  asked: asked,
  readings: [
    for (final (d, v, low) in daysAgo)
      Reading(
        measure: id,
        at: now.subtract(Duration(days: d)),
        value: v,
        low: low,
      ),
  ],
);

void main() {
  test('every measure has its own id and a name in both languages', () {
    expect({for (final m in catalogue) m.id}, hasLength(catalogue.length));
    expect(catalogue.where((m) => m.name.hi.isEmpty || m.name.en.isEmpty), isEmpty);
    expect(catalogue.where((m) => m.shape == Shape.choice && m.choices.length < 2), isEmpty);
    expect({for (final m in catalogue) m.topic}, containsAll(Topic.values.where((t) => t != Topic.medicines)));
  });

  test('a band includes its ends, a blood pressure of 130 is not below 130', () {
    const sugar = Target(low: 80, high: 110), pressure = Target(high: 130, secondHigh: 85);
    expect(state('glucose', [(0, 110, null)], target: sugar).against, Against.inside);
    expect(state('glucose', [(0, 112, null)], target: sugar).against, Against.above);
    expect(state('glucose', [(0, 79, null)], target: sugar).against, Against.below);
    expect(state('bp', [(0, 130, 80)], target: pressure).against, Against.above);
    expect(state('bp', [(0, 124, 85)], target: pressure).against, Against.above);
    expect(state('bp', [(0, 124, 79)], target: pressure).against, Against.inside);
  });

  test('a value is old a quarter after it was expected again', () {
    expect(state('weight', [(8, 78, null)]).old, isFalse);
    expect(state('weight', [(9, 78, null)]).old, isTrue);
    expect(state('temp', [(900, 37, null)]).old, isFalse, reason: 'it has no rhythm');
  });

  test('a missing value only matters when somebody asked for it', () {
    expect(state('ecg', []).look, Look.fine);
    expect(state('ecg', [], asked: true).look, Look.never);
  });

  test('a value without a target is plain, never fine', () {
    expect(state('hba1c', [(3, 6.1, null)]).look, Look.plain);
    expect(
      TopicNow(Topic.glucose, [
        state('hba1c', [(3, 6.1, null)]),
      ]).look,
      Look.plain,
    );
  });

  test('without alerts a value outside its target is only shown', () {
    const sugar = Target(low: 80, high: 110);
    final now = MeasureNow(
      measure: measureOf('glucose'),
      readings: [Reading(measure: 'glucose', at: DateTime(2026, 6, 12), value: 180)],
      now: DateTime(2026, 6, 12),
      target: sugar,
      alerts: false,
    );
    expect((now.off, now.look, now.against), (false, Look.plain, Against.above));
  });

  test('a topic with an open alert never looks fine, not even when the value is old', () {
    const sugar = Target(low: 80, high: 110);
    final off = state('glucose', [(40, 180, null)], target: sugar), fine = state('hba1c', [(3, 6.1, null)]);
    expect(TopicNow(Topic.glucose, [fine, off]).look, Look.off);
    expect(TopicNow(Topic.glucose, [fine, off]).worst, off);
  });

  test('it counts how long a value has been off', () {
    const sugar = Target(low: 80, high: 110);
    expect(
      state('glucose', [
        (4, 120, null),
        (3, 109, null),
        (2, 113, null),
        (1, 116, null),
        (0, 112, null),
      ], target: sugar).offInARow,
      3,
    );
  });
}
