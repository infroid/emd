import 'package:emd_api/emd_api.dart';

/// What a report comes to, worked out from the flags the lab printed. Never "fine" by default: a value that nobody judged counts as
/// one to look at. What it means is for a doctor.
class LabSummary {
  LabSummary(List<LabValue> values)
    : all = values.length,
      toLookAt = [
        for (final v in values)
          if (!_quiet.contains(v.flag)) v,
      ]..sort((a, b) => _weight(b.flag) - _weight(a.flag));

  final int all;

  /// The values that need a look, the most pressing first.
  final List<LabValue> toLookAt;

  bool get isEmpty => all == 0;
  bool get allInRange => all > 0 && toLookAt.isEmpty;

  /// The one flag they all share, so that one word can speak for all of them. Else null.
  ResultFlag? get sharedFlag {
    final flags = {for (final v in toLookAt) v.flag};
    return flags.length == 1 ? flags.single : null;
  }

  LabState get state => switch (toLookAt.firstOrNull?.flag) {
    null => isEmpty ? LabState.noResult : LabState.inRange,
    ResultFlag.pending || ResultFlag.notReviewed => LabState.waiting,
    ResultFlag.borderline => LabState.borderline,
    _ => LabState.outOfRange,
  };

  static const _quiet = {ResultFlag.normal, ResultFlag.negative, ResultFlag.benign};
  static int _weight(ResultFlag f) => switch (f) {
    ResultFlag.critical => 5,
    ResultFlag.high || ResultFlag.low || ResultFlag.abnormal || ResultFlag.positive => 4,
    ResultFlag.borderline => 3,
    _ => 2,
  };
}

enum LabState { noResult, inRange, borderline, outOfRange, waiting }
