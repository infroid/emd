import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/words.dart';

/// When something happened, as short as a row needs it.
extension ShortWhen on BuildContext {
  /// "12 min", "6 h", then the day.
  String agoShort(DateTime at) {
    final ago = say.now.difference(at);
    if (at.indiaDay != say.now.indiaDay || ago.isNegative) return dayShort(at.indiaDay);
    return ago.inMinutes < 60 ? '${ago.inMinutes} ${words.minuteShort}' : '${ago.inHours} ${words.hourShort}';
  }

  /// "Mon" for the last six days, "20 May" for any other.
  String dayShort(Day day) {
    final ago = say.now.indiaDay.since(day);
    return ago > 0 && ago < 7
        ? DateFormat('EEE', say.locale).format(DateTime.utc(day.year, day.month, day.day))
        : say.date(day);
  }
}
