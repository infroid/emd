import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/cared_person.dart';
import '../family_words.dart';

/// Whom this person looks after: the ring is the doses of today.
class CaredRings extends StatelessWidget {
  const CaredRings(this.people, {super.key});
  final List<CaredPerson> people;

  @override
  Widget build(BuildContext context) => _Group(context.words.familyYouLookAfter, [
    for (final p in people)
      if (context.stateOf(p) case final state)
        personRing(
          p.name,
          sub: state.text,
          subTone: state.tone,
          fill: p.dosesDue == null || p.dosesDue == 0 ? null : RingPieces(dosePartsOf(p)),
          say: context.words.careSayPerson(p.name, state.text),
          onPressed: () => context.openCared(p),
        ),
  ]);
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
        if (c.state == CarerState.invited ? w.familyInvited : w.familyUntil(context.untilDay(c.endsAt)) case final sub)
          personRing(
            c.name,
            sub: sub,
            subTone: c.state == CarerState.invited ? Tone.warn : Tone.muted,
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
