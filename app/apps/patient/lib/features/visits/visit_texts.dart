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

  /// The day and the time as the two facts of a page.
  List<(String, String)> whenFacts(DateTime at) => [
    (say.date(at.indiaDay), weekdayOf(at.indiaDay)),
    (say.time(at), words.visitsIndiaTime),
  ];

  /// What it is about, as the clinic wrote it, or the speciality.
  String aboutOf(Visit visit) => visit.reason ?? words.speciality(visit.doctor.speciality);

  /// Why the server said no to booking, moving or cancelling.
  String whyNot(String code) => words.visitsWhyNot(code);
}
