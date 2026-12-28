import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart' hide Notification;

import '../app/words.dart';
import 'visit_words.dart';

/// What a message of the server says, in the few words of a row: "Lipid panel is in".
extension NewsWords on BuildContext {
  String newsOf(Notification news) {
    final who = shortName(news.who ?? ''), about = news.about;
    return switch (news.kind) {
      NotificationKind.labResult => words.newsResult(about?.name ?? ''),
      NotificationKind.visitConfirmed => words.newsVisit,
      NotificationKind.consentRequested => words.newsAsked(who),
      NotificationKind.recordsViewed => words.newsSeen(who),
      NotificationKind.recordsSynced => words.newsSynced,
      NotificationKind.emergencyAccess => words.newsEmergency,
      NotificationKind.bodyPartChanged => words.newsBody(words.bodyPart(BodyPartId.fromJson(about?.id).name)),
      NotificationKind.dataCopyReady => words.newsCopy,
      NotificationKind.doseMissed => words.newsDoseMissed(callName(news.who ?? '')),
      NotificationKind.relativeSos => words.newsRelativeSos(callName(news.who ?? '')),
      NotificationKind.carerJoined => words.newsCarerJoined(callName(news.who ?? '')),
      NotificationKind.carerLeft => words.newsCarerLeft(callName(news.who ?? '')),
      NotificationKind.careEnded => words.newsCareEnded(callName(news.who ?? '')),
    };
  }
}

extension NewsPicture on Notification {
  Obj get obj => switch (kind) {
    NotificationKind.labResult => Obj.lab,
    NotificationKind.visitConfirmed => Obj.calendar,
    NotificationKind.consentRequested => Obj.key,
    NotificationKind.recordsViewed => Obj.seen,
    NotificationKind.recordsSynced => Obj.records,
    NotificationKind.emergencyAccess => Obj.sos,
    NotificationKind.bodyPartChanged => Obj.mannequin,
    NotificationKind.dataCopyReady => Obj.upload,
    NotificationKind.doseMissed => Obj.pillbottle,
    NotificationKind.relativeSos => Obj.sos,
    NotificationKind.carerJoined || NotificationKind.carerLeft || NotificationKind.careEnded => Obj.people,
  };
}
