import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// How a past or open request is written: only what is known, and never that somebody came unless the service said so.
extension RequestWords on BuildContext {
  String kindOf(EmergencyRequest r) => words.emergencyKind(r.answer == null ? r.kind.name : '${r.kind.name}Answered');

  /// "Cancelled", "Not sent". Null when it ended as it should: that needs no word.
  String? statusOf(EmergencyRequest r) =>
      r.state == EmergencyRequestState.ended ? null : words.emergencyState(r.state.name);

  /// "today, 4:30 PM", for the middle of a sentence. "Tue 9 Jun" keeps its letters.
  String within(DateTime at) {
    final day = say.day(at), near = [say.yesterday, say.today, say.tomorrow].contains(day);
    return '${near ? day.toLowerCase() : day}, ${say.time(at)}';
  }

  String eventOf(EmergencyTimelineEntry e) {
    final told = words.emergencyEvent(e.event.name, e.name ?? words.emergencyService);
    return e.until == null ? told : '$told, ${words.emergencyUntil(within(e.until!))}';
  }

  String itemsOf(List<EmergencyItem> items) =>
      items.isEmpty ? words.emergencyNothing : items.map((i) => words.emergencyItem(i.name)).join(', ');

  /// What came of it: one fact, and what else to know.
  (String, String) outcomeOf(EmergencyRequest r) => switch (r.kind) {
    EmergencyRequestKind.test => (words.emergencyTestDone, words.emergencyTestWords),
    EmergencyRequestKind.locationShare => _shared(r),
    EmergencyRequestKind.sos => _sos(r),
  };

  (String, String) _shared(EmergencyRequest r) {
    final end = within(r.endsAt ?? r.timeline.last.at), open = r.state == EmergencyRequestState.sharing;
    return (
      words.emergencySharedWith(r.contacts.map((c) => c.name).join(', ')),
      open ? words.emergencyTheySeeUntil(end) : words.emergencySharedTo(end),
    );
  }

  (String, String) _sos(EmergencyRequest r) {
    final w = words, last = r.timeline.last;
    EmergencyTimelineEntry? find(EmergencyEvent e) => r.timeline.where((x) => x.event == e).lastOrNull;
    final admitted = find(EmergencyEvent.admitted);
    return switch (r.state) {
      EmergencyRequestState.notSent => (w.emergencyState('notSent'), w.emergencyOutcomeNotSent),
      EmergencyRequestState.cancelled when r.answer != null => (w.emergencyEndAnswered, w.emergencyOutcomeAnswered),
      EmergencyRequestState.cancelled when r.attempt?.deliveredAt != null => (
        w.emergencyEndWaiting,
        w.emergencyOutcomeWaiting,
      ),
      EmergencyRequestState.cancelled when find(EmergencyEvent.deliveryFailed) != null => (
        w.emergencyState('notSent'),
        w.emergencyOutcomeNoService,
      ),
      EmergencyRequestState.cancelled => (w.emergencyEndSending, w.emergencyOutcomeSending),
      EmergencyRequestState.ended when admitted != null => (
        w.emergencyTakenTo(admitted.name ?? w.emergencyService),
        '${eventOf(last)}, ${say.time(last.at)}',
      ),
      EmergencyRequestState.ended => (w.emergencyEnded, '${eventOf(last)}, ${say.time(last.at)}'),
      _ => (w.emergencyStillOpenTitle, w.emergencyOutcomeOpen),
    };
  }

  EmdLeaf leafFor(DateTime at) => EmdLeaf(day: '${at.indiaDay.day}', month: say.month(at.indiaDay.month));
}

/// The picture of a request in every list.
Obj requestObj(EmergencyRequest r) => switch (r.kind) {
  EmergencyRequestKind.test => Obj.bell,
  EmergencyRequestKind.locationShare => Obj.pin,
  EmergencyRequestKind.sos when r.answer?.crew != null => Obj.ambulance,
  EmergencyRequestKind.sos => Obj.sos,
};

EmdIcon eventIcon(EmergencyEvent e) => switch (e) {
  EmergencyEvent.started || EmergencyEvent.triedAgain || EmergencyEvent.testStarted => EmdIcons.broadcast,
  EmergencyEvent.delivered => EmdIcons.send,
  EmergencyEvent.deliveryFailed => EmdIcons.wifiOff,
  EmergencyEvent.answered => EmdIcons.headset,
  EmergencyEvent.crewNamed || EmergencyEvent.crewArrived => EmdIcons.ambulance,
  EmergencyEvent.contactsTold => EmdIcons.people,
  EmergencyEvent.abhaAccessGranted => EmdIcons.unlock,
  EmergencyEvent.admitted => EmdIcons.hospital,
  EmergencyEvent.discharged => EmdIcons.house,
  EmergencyEvent.sharingStarted => EmdIcons.geoAlt,
  EmergencyEvent.closedByService || EmergencyEvent.testFinished => EmdIcons.checkLg,
  EmergencyEvent.cancelled || EmergencyEvent.sharingStopped || EmergencyEvent.sharingExpired => EmdIcons.xLg,
};

/// The stations of a request that fit side by side. The ones that say least go first, the whole list is under Details.
List<EmergencyTimelineEntry> mainStops(EmergencyRequest r) {
  const most = 6,
      least = [
        EmergencyEvent.delivered,
        EmergencyEvent.crewNamed,
        EmergencyEvent.contactsTold,
        EmergencyEvent.deliveryFailed,
        EmergencyEvent.triedAgain,
      ];
  final stops = [...r.timeline];
  for (final event in least) {
    if (stops.length > most) stops.removeWhere((e) => e.event == event);
  }
  return stops;
}
