import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'family_controller.dart';
import 'family_words.dart';

/// The consent this person gave as nominee, for someone who could not answer. It tells about the consent and never shows a record.
/// For a lawyer to confirm: all of its words.
class EmergencyAuthScreen extends ConsumerWidget {
  const EmergencyAuthScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdPage(
    head: EmdHead(context.words.familyConsent, leading: const BackKey()),
    children: [
      AsyncView(
        ref.watch(emergencyAuthorisationProvider(id)),
        onRetry: () => ref.invalidate(emergencyAuthorisationProvider(id)),
        builder: (_, consent) => _Consent(consent, now: ref.watch(nowProvider)),
      ),
    ],
  );
}

class _Consent extends StatelessWidget {
  const _Consent(this.consent, {required this.now});
  final EmergencyAuthorisation consent;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = consent, left = context.leftUntil(c.endsAt, now: now, byHours: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (left == null) ..._ended(context) else ..._running(context, left),
        const Gap.group(),
        EmdSigns([
          c.hospitalVerified
              ? SignItem(w.familyChecked, obj: Obj.shield)
              : SignItem(w.familyNotChecked, icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
          SignItem(w.familyPurpose(c.purpose.name), obj: Obj.ambulance),
          SignItem(w.familyOpened(c.openedCount), obj: Obj.seen),
        ]),
        const Gap(),
        EmdMore(w.familyApproved, children: [EmdFactLines(_facts(context))]),
      ],
    );
  }

  List<Widget> _running(BuildContext context, TimeLeft left) {
    final w = context.words, c = consent, patient = c.patientName;
    return [
      EmdDial.share(
        shareLeft(c.startedAt, c.endsAt, now),
        size: 190,
        tone: RingPart.late,
        label: w.familyLeft(left.number, left.unit),
        children: [
          DiscNumber(left.number),
          DiscSmall(w.familyUnitLeft(left.unit), tone: Tone.bad),
        ],
      ),
      const Gap.s(),
      Words.small(w.familyEndsItself(context.inSentence(c.endsAt)), center: true),
      const Gap(),
      EmdWay(
        at: 1,
        ride: Obj.records,
        from: WayEnd(patient, initials: initialsOf(patient), pic: pictureOf(patient)),
        to: WayEnd(c.hospital, initials: initialsOf(c.hospital), pic: pictureOf(c.hospital) ?? Obj.hospital),
        label: w.familySayGoesTo(patient, c.hospital),
      ),
      const Gap(),
      Words.title(w.familyNotYou, center: true),
      Words(w.familyAsNominee(firstName(patient)), tone: Tone.muted, center: true),
    ];
  }

  List<Widget> _ended(BuildContext context) => [
    EmdMoment(
      context.words.familyConsentEnded,
      obj: Obj.lock,
      words: context.words.familyConsentEndedWhy(context.inSentence(consent.endsAt)),
    ),
  ];

  /// All of what was approved, in full.
  List<FactLine> _facts(BuildContext context) {
    final w = context.words, say = context.say, c = consent, dates = c.recordDates;
    return [
      FactLine(w.familyPatient, c.patientName),
      FactLine(w.familyApprovedBy, w.familyYouNominee),
      FactLine(w.familyGoesTo, c.hospital),
      FactLine(w.familyAskedBy, c.doctorName),
      FactLine(w.familyFor, w.familyPurpose(c.purpose.name)),
      FactLine(w.familyIncludes, asLine(c.kinds.map((k) => w.familyFact(k.name)))),
      FactLine(w.familyRecordsFrom, w.familyDates(say.date(dates.from, year: true), say.date(dates.to, year: true))),
      FactLine(w.familyStarted, say.dayTime(c.startedAt)),
      FactLine(c.endsAt.isAfter(now) ? w.familyEnds : w.familyEnded, say.dayTime(c.endsAt)),
      FactLine(w.familyOpenedName, w.familyOpenedTimes(c.openedCount)),
    ];
  }
}
