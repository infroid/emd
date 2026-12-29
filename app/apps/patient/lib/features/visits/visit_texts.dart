import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/words.dart';

/// How a visit and its time are written on the pages of this feature.
extension VisitTexts on BuildContext {
  /// "Tuesday", or short "Tue".
  String weekdayOf(Day day, {bool short = false}) =>
      DateFormat(short ? 'E' : 'EEEE', say.locale).format(DateTime.utc(day.year, day.month, day.day));

  /// "June"
  String monthOf(Day day) => DateFormat('LLLL', say.locale).format(DateTime.utc(day.year, day.month));

  /// The day, the time and the number in the queue as the facts of a page. [come]: with the time to be there for a visit that is ahead.
  List<(String, String)> whenFacts(DateTime at, {int? minutes, bool come = false, String? token}) => [
    (say.date(at.indiaDay), weekdayOf(at.indiaDay)),
    (
      say.time(at),
      come
          ? words.visitsComeAt(say.time(at.subtract(const Duration(minutes: 10))))
          : (minutes == null ? words.visitsStarts : words.visitsMinutes(minutes)),
    ),
    if (token != null) (token, words.visitsYourNumber),
  ];

  /// What it is about, as the clinic or the person wrote it, or the speciality.
  String aboutOf(Visit visit) {
    final topic = visit.topic;
    return visit.reason ?? (topic == null ? words.speciality(visit.doctor.speciality) : words.visitsTopic(topic.name));
  }

  /// Why the server said no to booking, moving or cancelling.
  String whyNot(String code) => words.visitsWhyNot(code);
}
