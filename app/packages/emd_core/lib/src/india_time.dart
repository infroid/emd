import 'package:emd_api/emd_api.dart' show Day;

/// The app thinks in one time zone, India, whatever the phone is set to: a visit at 4:30 PM is at 4:30 PM in the clinic.
/// India has one zone and no summer time, so the shift is always the same.
extension IndiaTime on DateTime {
  static const _shift = Duration(hours: 5, minutes: 30);

  /// The clock on an Indian wall. Only for reading its hour, minute and day, never to compare with another moment.
  DateTime get india => toUtc().add(_shift);

  /// The day it is in India at this moment.
  Day get indiaDay {
    final t = india;
    return Day(t.year, t.month, t.day);
  }

  /// Minutes since midnight in India.
  int get minuteOfDay {
    final t = india;
    return t.hour * 60 + t.minute;
  }
}

extension DayInIndia on Day {
  /// The moment this day has the given time in India.
  DateTime at(int minuteOfDay) =>
      DateTime.utc(year, month, day).subtract(IndiaTime._shift).add(Duration(minutes: minuteOfDay));
}

/// `08:30` as minutes since midnight.
int minutesOf(String hhmm) {
  final [h, m] = hhmm.split(':');
  return int.parse(h) * 60 + int.parse(m);
}

/// Minutes since midnight as `08:30`.
String hhmm(int minutes) => '${'${minutes ~/ 60}'.padLeft(2, '0')}:${'${minutes % 60}'.padLeft(2, '0')}';
