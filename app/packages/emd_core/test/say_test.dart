import 'package:emd_core/emd_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(initializeDateFormatting);
  final now = DateTime.utc(2026, 6, 12, 7, 35);
  final say = Say(locale: 'en', now: now, today: 'Today', tomorrow: 'Tomorrow', yesterday: 'Yesterday');

  test('days are named from here, in the time of India', () {
    expect(say.dayTime(DateTime.utc(2026, 6, 12, 11)), 'Today, 4:30 PM');
    expect(say.day(DateTime.utc(2026, 6, 12, 18, 29)), 'Today');
    expect(say.day(DateTime.utc(2026, 6, 12, 18, 30)), 'Tomorrow');
    expect(say.day(DateTime.utc(2026, 6, 9, 7)), 'Tue 9 Jun');
    expect(say.day(DateTime.utc(2025, 10, 9, 7)), '9 Oct 2025');
    expect(say.longDay(now), 'Friday, 12 June');
  });

  test('money, numbers, sizes and lengths of time', () {
    expect(say.money(54900), '₹549');
    expect(say.money(12345600), '₹1,23,456');
    expect(say.money(9950), '₹99.50');
    expect(say.number(6420), '6,420');
    expect(say.number(78.0, decimals: 1), '78');
    expect(say.number(78.0, decimals: 1, exact: true), '78.0');
    expect(say.size(240000), '240 KB');
    expect(say.span(const Duration(minutes: 402)), '6 h 42 min');
  });

  test('quiet hours can run over midnight', () {
    const night = QuietHours(from: 22 * 60, to: 7 * 60);
    expect(night.covers(DateTime.utc(2026, 6, 12, 17)), isTrue); // 10:30 PM
    expect(night.covers(DateTime.utc(2026, 6, 12, 1)), isTrue); // 6:30 AM
    expect(night.covers(now), isFalse);
  });

  test('an age changes on the birthday', () {
    expect(ageOn(Day(2026, 3, 13), Day(1991, 3, 14)), 34);
    expect(ageOn(Day(2026, 3, 14), Day(1991, 3, 14)), 35);
    expect(bmi(weightKg: 78, heightCm: 175), 25.5);
  });
}
