import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';

/// Who does a check-up or a test. For a clinician to confirm.
const _specialities = {'hba1c': 'endocrinology', 'eyeCheck': 'ophthalmology', 'dentist': 'dentistry'};

/// Booking what the person can not do at home.
extension Booking on BuildContext {
  bool canBook(Measure m) => m.fromLab || m.topic == Topic.checks;

  /// "Book the eye check", "Book the blood test".
  String bookWords(Measure m) => m.fromLab ? words.trackBookTest : words.trackBookThe(nameOf(m).toLowerCase());

  void book(Measure m) => switch (_specialities[m.id]) {
    final speciality? => open('specialtyDocs', {'id': speciality}),
    null => open('doctors'),
  };
}
