/// A day in the calendar, without a time or a time zone: a birthday, the date of a lab report.
extension type const Day._(DateTime _at) {
  Day(int year, [int month = 1, int day = 1]) : _at = DateTime.utc(year, month, day);

  /// `2026-06-12`.
  factory Day.parse(String words) {
    final [y, m, d] = words.split('-').map(int.parse).toList();
    return Day(y, m, d);
  }

  int get year => _at.year;
  int get month => _at.month;
  int get day => _at.day;

  /// Monday is 1, Sunday is 7.
  int get weekday => _at.weekday;

  Day add(int days) => Day(year, month, day + days);

  /// How many days this is after [other].
  int since(Day other) => _at.difference(other._at).inDays;
  bool operator <(Day other) => _at.isBefore(other._at);
  bool operator >(Day other) => _at.isAfter(other._at);

  /// Midnight in UTC, for the formats of `intl`, which want a [DateTime].
  DateTime get atMidnight => _at;

  /// `2026-06-12`.
  String get iso => _at.toIso8601String().substring(0, 10);
}

Day dayFromJson(String words) => Day.parse(words);
String dayToJson(Day day) => day.iso;
