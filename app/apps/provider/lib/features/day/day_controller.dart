import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';

/// What the follow-ups hold besides replies.
extension RoutineOnes on FollowUps {
  List<ClinicRefillRequest> get openRefills => refillRequests.where((r) => r.approvedAt == null).toList();
  List<OnTrackGroup> get unread => onTrack.where((g) => g.readAt == null).toList();

  /// How many people without the app still wait for the call of the clinic.
  int get toCallNow => toCall.where((p) => p.calledAt == null).length;

  /// How many patients are on track and not marked as read.
  int get onTrackNow => unread.fold(0, (sum, g) => sum + g.count);

  /// All that was finished, the newest first.
  List<Finished> get finished => [
    for (final r in replies)
      if (r.doneAt != null) FinishedReply(r.doneAt!, r),
    for (final r in refillRequests)
      if (r.approvedAt != null) FinishedRefill(r.approvedAt!, r),
    for (final g in onTrack)
      if (g.readAt != null) FinishedOnTrack(g.readAt!, g),
  ]..sort((a, b) => b.at.compareTo(a.at));
}

/// One line of what is done. Only a reply can be put back.
@immutable
sealed class Finished {
  const Finished(this.at);
  final DateTime at;
}

class FinishedReply extends Finished {
  const FinishedReply(super.at, this.reply);
  final PatientReply reply;
}

class FinishedRefill extends Finished {
  const FinishedRefill(super.at, this.refill);
  final ClinicRefillRequest refill;
}

class FinishedOnTrack extends Finished {
  const FinishedOnTrack(super.at, this.group);
  final OnTrackGroup group;
}
