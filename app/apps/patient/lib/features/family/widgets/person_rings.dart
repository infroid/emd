import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/cared_person.dart';
import '../family_words.dart';

/// Whom this person helps, each with the one thing that matters now: the day of somebody they look after, records they may look at, an
/// emergency consent that runs. Two things are never mixed: a share is seen by this person, an emergency consent only by the hospital.
class HelpedRings extends StatelessWidget {
  const HelpedRings(this.people, {super.key, required this.family, required this.now});
  final List<CaredPerson> people;

  /// Null while it loads, or when it did not: then the page says so below.
  final Family? family;
  final DateTime now;

  @override
  Widget build(BuildContext context) => _Group(context.words.familyYouHelp, [
    for (final p in people) _day(context, p),
    for (final r in family?.nomineeRoles ?? const <NomineeRole>[])
      if (r.runsAt(now)) _emergency(context, r),
    for (final s in family?.sharesAt(now) ?? const <IncomingShare>[]) _records(context, s),
  ]);

  /// The ring is the doses of today.
  RingItem _day(BuildContext context, CaredPerson p) {
    final waits = p.state == CaredPersonState.waiting;
    final state = waits ? (text: context.words.familyWaits, tone: Tone.warn) : context.stateOf(p);
    return personRing(
      p.name,
      sub: state.text,
      subTone: state.tone,
      fill: p.dosesDue == null || p.dosesDue == 0 ? null : RingPieces(dosePartsOf(p)),
      say: context.words.careSayPerson(p.name, state.text),
      onPressed: () => context.openCared(p),
    );
  }

  RingItem _records(BuildContext context, IncomingShare s) {
    final sub = context.words.familyRecordsUntil(context.untilDay(s.endsAt));
    return personRing(
      s.ownerName,
      sub: sub,
      say: '${s.ownerName}, $sub',
      onPressed: () => context.open('familyMember', {'id': s.id}),
    );
  }

  RingItem _emergency(BuildContext context, NomineeRole r) {
    final w = context.words, left = context.leftUntil(r.authorisedUntil!, now: now, byHours: true)!;
    final state = w.familyEmergencyLeft(left.number, left.unit);
    return personRing(
      r.patientName,
      sub: state,
      tone: RingPart.late,
      say: '${r.patientName}, $state',
      onPressed: () => context.open('emergencyAuth', {'id': r.authorisationId!}),
    );
  }
}

/// Who looks after this person, and who was asked to.
class CarerRings extends StatelessWidget {
  const CarerRings(this.carers, {super.key});
  final List<Carer> carers;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return _Group(w.familyLookAfterYou, [
      for (final c in carers)
        if (switch (c.state) {
              CarerState.invited => w.familyInvited,
              CarerState.accepted => w.familyConfirm,
              CarerState.active => w.familyUntil(context.untilDay(c.endsAt)),
            }
            case final sub)
          personRing(
            c.name,
            sub: sub,
            subTone: c.state == CarerState.active ? Tone.muted : Tone.warn,
            say: '${c.name}, $sub',
            onPressed: () => context.open('carer', {'id': c.id}),
          ),
    ]);
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.items);
  final String title;
  final List<RingItem> items;

  @override
  Widget build(BuildContext context) => items.isEmpty
      ? const SizedBox.shrink()
      : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [EmdSection(title), EmdRings(items)]);
}

/// A face, or the first letters of a name.
RingItem personRing(
  String name, {
  required String sub,
  Tone? subTone,
  RingPart tone = RingPart.done,
  RingFill? fill,
  required String say,
  required VoidCallback onPressed,
}) {
  final face = pictureOf(name);
  return RingItem(
    name,
    sub: sub,
    subTone: subTone,
    obj: face,
    number: face == null ? initialsOf(name) : null,
    tone: tone,
    fill: fill,
    say: say,
    onPressed: onPressed,
  );
}
