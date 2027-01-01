import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// How a visit is written everywhere in the app.
extension VisitWords on BuildContext {
  /// "video", "by phone", "in clinic".
  String howOf(VisitKind kind) => words.visitHow(kind.name);

  /// The day of a visit as a leaf of a calendar.
  EmdLeaf leafOf(DateTime at) => EmdLeaf(day: '${at.indiaDay.day}', month: say.month(at.indiaDay.month));
}

/// "Dr. Rao" where the row has little room and the full name is one tap away.
String shortName(String name) =>
    name.startsWith('Dr. ') && name.split(' ').length > 2 ? 'Dr. ${name.split(' ').last}' : name;

/// What a button calls somebody: the first name, and a doctor by the last one.
String callName(String name) => name.startsWith('Dr. ') ? 'Dr. ${name.split(' ').last}' : name.split(' ').first;

/// The one line of a visit: who, when, how. One that is over says what it was about, or that it did not take place. On its day a visit in the
/// clinic offers what comes next: the check-in, then the place in the queue.
class VisitRow extends ConsumerWidget {
  const VisitRow(this.visit, {super.key}) : large = false;

  /// With a larger face, on the page of all visits.
  const VisitRow.large(this.visit, {super.key}) : large = true;
  final Visit visit;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = visit.startsAt, who = visit.doctor.name, initials = initialsOf(who), pic = pictureOf(who);
    final next = _next(context, ref);
    final row = EmdRow(
      who,
      lead: large ? EmdAvatar(initials, pic: pic, size: 60) : EmdAvatar(initials, pic: pic),
      sub: _sub(context),
      end: at == null || next != null ? null : context.leafOf(at),
      opens: next == null ? null : false,
      say: [who, if (at != null) context.say.dayTime(at), _state(context) ?? context.howOf(visit.kind)].join(', '),
      onPressed: () => context.open('apptDetail', {'id': visit.id}),
    );
    return next == null ? row : SideBySide(start: row, end: next);
  }

  /// Null on any other day. Without an ABHA the desk checks the person in.
  Widget? _next(BuildContext context, WidgetRef ref) {
    final w = context.words, today = visit.startsAt?.indiaDay == ref.watch(nowProvider).indiaDay;
    if (!today || visit.status != VisitStatus.booked || visit.kind != VisitKind.inPerson) return null;
    final scans = visit.checkedInAt == null && ref.watch(abhaProvider).value?.account != null;
    return EmdButton.secondary(
      scans ? w.visitCheckIn : w.visitQueue,
      small: true,
      onPressed: () => scans ? context.open('abhaScan') : context.open('queue', {'id': visit.id}),
    );
  }

  String _sub(BuildContext context) {
    final at = visit.startsAt;
    return _state(context) ??
        (at == null ? context.words.visitNoTime : '${context.say.time(at)}, ${context.howOf(visit.kind)}');
  }

  /// Null while it is still to come.
  String? _state(BuildContext context) => switch (visit.status) {
    VisitStatus.booked => null,
    VisitStatus.done => visit.reason ?? context.words.speciality(visit.doctor.speciality),
    VisitStatus.cancelled => context.words.visitCancelled,
    VisitStatus.didNotHappen => context.words.visitMissed,
  };
}
