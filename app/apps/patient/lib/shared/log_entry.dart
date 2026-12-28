import 'package:emd_core/emd_core.dart';

enum LogFault { missing, unlikely, notLower }

/// What was typed, and what is wrong with it. It only refuses what can not be, it never says what a value means.
class LogEntry {
  LogEntry(this.measure, String first, String second, {int? answer})
    : _first = measure.shape == Shape.choice ? answer : _number(measure, first),
      _second = measure.shape == Shape.span && second.trim().isEmpty ? 0 : _number(measure, second);
  final Measure measure;
  final num? _first, _second;

  /// A comma is the point of 36,8 and the thousand of 6,420.
  static num? _number(Measure m, String text) => num.tryParse(text.trim().replaceAll(',', m.decimals > 0 ? '.' : ''));
  static LogFault? _check(num? n, (num, num)? canBe) => n == null
      ? LogFault.missing
      : canBe != null && (n < canBe.$1 || n > canBe.$2)
      ? LogFault.unlikely
      : null;

  num? get value => measure.shape == Shape.span && _first != null ? _first * 60 + (_second ?? 0) : _first;
  num? get low => measure.shape == Shape.pair ? _second : null;

  LogFault? get firstFault => measure.shape == Shape.choice ? null : _check(value, measure.canBe);
  LogFault? get secondFault => switch (measure.shape) {
    Shape.pair =>
      _check(_second, measure.canBeLow) ?? (_first != null && _second! >= _first ? LogFault.notLower : null),
    Shape.span => _check(_second, const (0, 59)),
    _ => null,
  };
  bool get fits => value != null && firstFault == null && secondFault == null;
}
