import 'package:emd_provider/shared/vitals.dart';
import 'package:flutter_test/flutter_test.dart';

/// When a doctor is told at once. The numbers and where each one comes from: `docs/findings/warning-limits-staff.md`.
void main() {
  void danger(int? age, Vital v, {required List<double> yes, required List<double> no}) {
    for (final x in yes) {
      expect(v.alarm(x, age), isTrue, reason: '${v.name} $x at $age');
    }
    for (final x in no) {
      expect(v.alarm(x, age), isFalse, reason: '${v.name} $x at $age');
    }
  }

  test('a grown-up', () {
    danger(45, Vital.oxygen, yes: [93, 88], no: [94, 98]);
    danger(45, Vital.pulse, yes: [49, 121], no: [50, 120]);
    danger(45, Vital.breaths, yes: [23, 9], no: [22, 12]);
    danger(45, Vital.upper, yes: [89, 180], no: [90, 179]);
    danger(45, Vital.lower, yes: [120], no: [119, 50]);
    danger(45, Vital.sugar, yes: [69, 251], no: [70, 250]);
    danger(null, Vital.heat, yes: [34.9, 39.1], no: [35, 39]);
  });

  test('a child has limits of its own, by age', () {
    danger(0, Vital.breaths, yes: [50], no: [49]);
    danger(3, Vital.breaths, yes: [40], no: [39, 30]);
    danger(8, Vital.breaths, yes: [21], no: [20]);
    danger(0, Vital.pulse, yes: [181], no: [180, 140]);
    danger(3, Vital.pulse, yes: [121], no: [120]);
    danger(0, Vital.heat, yes: [37.5, 35.4], no: [37.4, 36]);
    danger(3, Vital.heat, yes: [39.1], no: [38.5]);
    danger(0, Vital.upper, yes: [69], no: [70]);
    danger(5, Vital.upper, yes: [79, 140], no: [80, 139]);
    danger(5, Vital.oxygen, yes: [91], no: [92]);
    danger(5, Vital.sugar, yes: [69, 251], no: [70, 250]);
  });

  test('a weight is never a danger by itself', () {
    danger(3, Vital.weight, yes: [], no: [2, 90]);
    danger(40, Vital.height, yes: [], no: [60, 220]);
  });

  test('what was measured before today does not count as of today', () {
    final noon = DateTime.utc(2026, 6, 12, 6, 30), one = DateTime.utc(2026, 6, 12, 7, 30);
    const last = Measured({Vital.weight: 9.1, Vital.height: 74});
    expect(last.ofToday.values, isEmpty);
    final now = last.and(const {Vital.heat: 38.2}, at: noon).and(const {Vital.pulse: 120}, at: one, by: 'Rita');
    expect(now.ofToday.values, const {Vital.heat: 38.2, Vital.pulse: 120.0});
    expect((now.ofToday.timeOf(Vital.heat), now.ofToday.at, now.ofToday.by), (noon, one, 'Rita'));
  });

  test('each value keeps the time at which it was measured', () {
    final noon = DateTime.utc(2026, 6, 12, 6, 30), one = DateTime.utc(2026, 6, 12, 7, 30);
    final before = Measured(const {Vital.oxygen: 91, Vital.upper: 126, Vital.lower: 82}, at: noon, by: 'Rita');
    final now = before.and(const {Vital.upper: 190}, at: one, by: 'Reshma');
    expect((now.timeOf(Vital.oxygen), now.timeOf(Vital.upper), now.at), (noon, one, one));
    expect(now.fresh, const {Vital.upper: 190.0});
    expect(now.pressure, '190', reason: 'the lower number is from another time');
    expect(now.and(const {Vital.upper: 150, Vital.lower: 90}, at: one).pressure, '150/90');
  });
}
