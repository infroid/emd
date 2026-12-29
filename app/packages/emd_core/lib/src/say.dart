import 'package:emd_api/emd_api.dart' show Day;
import 'package:intl/intl.dart';

import 'india_time.dart';

/// How times, days, money and numbers are written. One way in the whole app, in the language of the person.
/// Call `initializeDateFormatting()` of `intl` once at the start.
class Say {
  Say({required this.locale, required this.now, required this.today, required this.tomorrow, required this.yesterday});

  final String locale;
  final DateTime now;

  /// The words for the three days around now: "Today", "Tomorrow", "Yesterday".
  final String today, tomorrow, yesterday;

  /// 4:30 PM
  String time(DateTime at) => DateFormat('h:mm a', locale).format(at.india);

  /// 4:30 PM, from minutes since midnight.
  String clock(int minuteOfDay) =>
      DateFormat('h:mm a', locale).format(DateTime.utc(2000).add(Duration(minutes: minuteOfDay)));

  /// Today, Tomorrow, Yesterday, else Tue 9 Jun, and with the year when it is another one.
  String day(DateTime at) => onDay(at.indiaDay);

  String onDay(Day d) {
    final away = d.since(now.indiaDay);
    if (away.abs() <= 1) return [yesterday, today, tomorrow][away + 1];
    return date(d, weekday: d.year == now.indiaDay.year);
  }

  /// Today, 4:30 PM
  String dayTime(DateTime at) => '${day(at)}, ${time(at)}';

  /// 9 Jun, or 9 Jun 2025 when it is not this year. With [weekday]: Tue 9 Jun.
  String date(Day d, {bool weekday = false, bool year = false}) {
    final pattern = [if (weekday) 'E', 'd MMM', if (year || d.year != now.indiaDay.year) 'y'].join(' ');
    return DateFormat(pattern, locale).format(DateTime.utc(d.year, d.month, d.day));
  }

  /// Jun
  String month(int month) => DateFormat('MMM', locale).format(DateTime.utc(2000, month));

  /// Friday, 12 June
  String longDay(DateTime at) => DateFormat('EEEE, d MMMM', locale).format(at.india);

  /// ₹549, ₹1,23,456, and ₹99.50 only when there are paise.
  String money(int paise) {
    final whole = paise % 100 == 0;
    return NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: whole ? 0 : 2).format(paise / 100);
  }

  /// 6,420 or 36.8. At most [decimals], or with [exact] always that many: 78.0 kg.
  String number(num n, {int decimals = 0, bool exact = false}) =>
      (NumberFormat.decimalPattern('en_IN')
            ..maximumFractionDigits = decimals
            ..minimumFractionDigits = exact ? decimals : 0)
          .format(n);

  /// 240 KB, 1.2 MB
  String size(int bytes) =>
      bytes < 1000 * 1000 ? '${(bytes / 1000).ceil()} KB' : '${number(bytes / (1000 * 1000), decimals: 1)} MB';

  /// 6 h 42 min
  String span(Duration d, {String hours = 'h', String minutes = 'min'}) {
    final h = d.inHours, m = d.inMinutes % 60;
    return [if (h > 0) '$h $hours', if (m > 0 || h == 0) '$m $minutes'].join(' ');
  }
}
