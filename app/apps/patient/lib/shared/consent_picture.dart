import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'consent_words.dart';

/// What a request and a consent have in common: who, what for, which records and how long.
@immutable
class ConsentFacts {
  ConsentFacts.asked(ConsentRequest request)
    : who = request.from,
      artefactId = request.artefactId,
      purpose = request.purpose,
      kinds = request.kinds,
      dates = request.recordDates,
      days = request.accessDays,
      given = null;
  ConsentFacts.given(Consent consent)
    : who = consent.to,
      artefactId = consent.artefactId,
      purpose = consent.purpose,
      kinds = consent.kinds,
      dates = consent.recordDates,
      days = consent.endsAt.difference(consent.givenAt).inDays,
      given = (at: consent.givenAt, endsAt: consent.endsAt);

  final ConsentParty who;
  final String artefactId;
  final ConsentPurpose purpose;

  /// Empty for an emergency: that opens only [emergencyFacts].
  final List<RecordKind> kinds;
  final DateRange? dates;
  final int days;

  /// Null: it is only asked for.
  final ({DateTime at, DateTime endsAt})? given;
}

/// The person, their records on the way, and who asks for them or can read them. Whoever is in no register is marked under the name.
class ConsentWay extends ConsumerWidget {
  const ConsentWay(this.who, {super.key, required this.at, required this.label, this.ride = Obj.records});
  final ConsentParty who;

  /// 0: nothing has gone yet. 1: they can read.
  final double at;
  final String label;
  final Obj ride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, me = ref.watch(personProvider).value?.name ?? '', checked = who.registryCheck != null;
    return EmdWay(
      at: at,
      ride: ride,
      from: WayEnd(
        w.consentYou,
        pic: pictureOf(me) ?? (me.isEmpty ? Obj.user : null),
        initials: initialsOf(me),
        sub: at == 0 ? w.consentNothingYet : null,
      ),
      to: WayEnd(
        who.name,
        pic: pictureOf(who.name),
        initials: initialsOf(who.name),
        sub: checked ? context.placeOf(who) : w.consentNotVerified,
        tone: checked ? Tone.muted : Tone.warn,
      ),
      label: checked ? label : '$label. ${w.consentNotVerified}.',
    );
  }
}

/// Whether an official register knows who this is. Nobody is called checked who was not found in one.
class ConsentChecked extends StatelessWidget {
  const ConsentChecked(this.who, {super.key});
  final ConsentParty who;

  @override
  Widget build(BuildContext context) {
    final w = context.words, check = who.registryCheck;
    return switch (check?.registry) {
      null => EmdNote(w.consentNotChecked, tone: Tone.warn),
      ConsentRegistry.doctorRegister => EmdNote(
        w.consentDoctorChecked(context.say.date(check!.checkedOn)),
        icon: EmdIcons.patchCheck,
      ),
      ConsentRegistry.healthFacilityRegistry => EmdNote(w.consentPlaceChecked, icon: EmdIcons.patchCheck),
    };
  }
}

/// Who, what and until when, as one picture: of a consent that runs, or of one that is only asked for.
class ConsentPicture extends StatelessWidget {
  const ConsentPicture(this.facts, {super.key});
  final ConsentFacts facts;

  @override
  Widget build(BuildContext context) {
    final w = context.words, f = facts, asked = f.given == null, name = f.who.name, n = f.kinds.length;
    final who = '$name, ${context.whatIs(f.who)}', dates = f.dates;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConsentWay(f.who, at: asked ? 0 : 1, label: asked ? w.consentSayAsks(who) : w.consentSaySees(who)),
        const Gap.s(),
        Words.title(
          n == 0 ? w.consentCanSeeFacts(name) : (asked ? w.consentAsksFor(name, n) : w.consentCanSee(name, n)),
          center: true,
        ),
        const Gap.s(),
        Words(w.consentWhy(f.purpose.name), tone: Tone.muted, center: true),
        const Gap(),
        EmdRings([
          for (final kind in f.kinds) RingItem(context.kindOfRecord(kind), obj: kindObj(kind)),
          if (n == 0)
            for (final fact in emergencyFacts) RingItem(context.factName(fact), obj: factObj(fact)),
          _time(context),
        ]),
        if (dates != null) ...[const Gap(), Words.small(w.consentViewDated(context.datesOf(dates)), center: true)],
      ],
    );
  }

  /// The number of days in a ring that empties while the consent runs.
  RingItem _time(BuildContext context) {
    final w = context.words, given = facts.given, now = context.say.now;
    final span = given == null ? spanOf(facts.days) : spanUntil(given.endsAt, now), long = context.longOf(span);
    final all = given?.endsAt.difference(given.at).inMinutes ?? 0;
    return RingItem(
      given == null ? w.consentIfYes : w.consentLeft,
      number: '${span.n}',
      unit: w.consentUnit(span.unit, span.n),
      fill: RingShare(given == null || all == 0 ? 1 : given.endsAt.difference(now).inMinutes / all),
      say: given == null ? w.consentSayIfYes(long) : w.consentSayLeft(long),
    );
  }
}
