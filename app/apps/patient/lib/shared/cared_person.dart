import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'visit_words.dart';

/// Somebody this person looks after. Only Family and the pages below it show them, and Home while an SOS of theirs is open.
extension CaredWords on BuildContext {
  String careItem(CareItem item) => words.careItem(item.name);

  /// What to know first: an SOS, a dose that is not marked, or how many are taken. An SOS is red, a dose is not: it can still be taken.
  ({String text, Tone tone}) stateOf(CaredPerson p) {
    final w = words, due = p.dosesDue;
    if (p.sosAt case final at?) return (text: w.careSos(say.time(at)), tone: Tone.bad);
    if (p.dosesMissed case final n? when n > 0) return (text: w.careNotMarked(n), tone: Tone.warn);
    if (due != null) return (text: w.careTaken(p.dosesTaken ?? 0, due), tone: Tone.muted);
    return (text: w.careNoNews, tone: Tone.muted);
  }

  void openCared(CaredPerson p) => open('caredPerson', {'id': p.id});
}

Obj careItemObj(CareItem item) => switch (item) {
  CareItem.doses => Obj.pillbottle,
  CareItem.missedDose => Obj.bell,
  CareItem.visits => Obj.calendar,
  CareItem.lowStock => Obj.box,
  CareItem.readings => Obj.cuff,
  CareItem.sos => Obj.sos,
};

/// Somebody this person looks after sent an SOS: who, when, and what to do. It stands above everything, on Home and on the page about them.
class SosRow extends StatelessWidget {
  const SosRow(this.person, {super.key, this.opens = true});
  final CaredPerson person;

  /// Not on the page about them: the call is right there.
  final bool opens;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: EmdRow(
      context.words.careSosOf(callName(person.name)),
      obj: Obj.sos,
      sub: context.words.careCallNow,
      subTone: Tone.bad,
      when: context.say.time(person.sosAt!),
      onPressed: opens ? () => context.openCared(person) : null,
    ),
  );
}

/// The doses of today, a piece for each: taken, not marked although late, or still to come. [doses] in their order when the page has them,
/// else the counts are enough.
List<RingPart> dosePartsOf(CaredPerson p, {List<CareDose>? doses, DateTime? now}) {
  if (doses != null && now != null) {
    return [
      for (final d in doses) d.takenAt != null ? RingPart.done : (d.isMissed(now) ? RingPart.watch : RingPart.todo),
    ];
  }
  final due = p.dosesDue ?? 0, taken = p.dosesTaken ?? 0, late = taken + (p.dosesMissed ?? 0);
  return [for (var i = 0; i < due; i++) i < taken ? RingPart.done : (i < late ? RingPart.watch : RingPart.todo)];
}

/// Their doses of today as a ring, a piece for each: taken, not marked although it is late, or still to come. The face where nothing was
/// shown or sent yet.
class CaredDial extends StatelessWidget {
  const CaredDial(this.person, {super.key, this.doses, required this.now, this.size = 220});
  final CaredPerson person;

  /// In order, when the page has them. Else the counts are enough.
  final List<CareDose>? doses;
  final DateTime now;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = person, state = context.stateOf(p), due = p.dosesDue ?? 0, taken = p.dosesTaken ?? 0;
    final label = context.words.careSayPerson(p.name, state.text), face = pictureOf(p.name);
    final portrait = face == null ? DiscNumber(initialsOf(p.name)) : EmdObject(face, size: size * .36);
    if (due == 0) {
      return EmdDial.plain(size: size * .84, label: label, children: [portrait, DiscSmall(state.text)]);
    }
    return EmdDial.parts(
      dosePartsOf(p, doses: doses, now: now),
      size: size,
      label: label,
      children: [portrait, DiscSmall(context.words.careTaken(taken, due))],
    );
  }
}
