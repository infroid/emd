import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'family_words.dart';
import 'widgets/nominee_sheet.dart';
import 'widgets/person_rings.dart';

/// Everybody around this person: whom they look after, who looks after them, what others share with them, and who named them as nominee.
class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = ref.watch(nowProvider);
    final people = ref.watch(caredPeopleProvider),
        carers = ref.watch(carersProvider),
        family = ref.watch(familyProvider);
    final nobody =
        (people.value?.isEmpty ?? false) && (carers.value?.isEmpty ?? false) && (family.value?.isEmptyAt(now) ?? false);
    void ask() => context.open('inviteCarer');
    return EmdPage(
      head: EmdHead(w.familyTitle, leading: const BackKey()),
      foot: nobody ? null : EmdFoot(children: [EmdButton.quiet(w.familyAskSomeone, onPressed: ask)]),
      children: nobody
          ? [
              EmdEmpty(
                w.familyAskNobody,
                obj: Obj.people,
                words: w.familyAskWhy,
                action: w.familyAskSomeone,
                onAction: ask,
              ),
            ]
          : [
              AsyncView(
                people,
                part: true,
                rows: 2,
                onRetry: () => ref.invalidate(caredPeopleProvider),
                builder: (_, people) => CaredRings(people),
              ),
              AsyncView(
                carers,
                part: true,
                rows: 1,
                onRetry: () => ref.invalidate(carersProvider),
                builder: (_, carers) => CarerRings(carers),
              ),
              AsyncView(
                family,
                rows: 2,
                onRetry: () => ref.invalidate(familyProvider),
                builder: (_, family) => _Others(family),
              ),
            ],
    );
  }
}

extension on Family {
  List<IncomingShare> sharesAt(DateTime now) => shares.where((s) => s.endsAt.isAfter(now)).toList();
  bool isEmptyAt(DateTime now) => nomineeRoles.isEmpty && sharesAt(now).isEmpty;
}

/// Two different things: records someone lets the person look at, and people who named them as nominee, where a hospital gets the records
/// and never the person.
class _Others extends ConsumerWidget {
  const _Others(this.family);
  final Family family;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, roles = family.nomineeRoles, now = ref.watch(nowProvider);
    final shares = family.sharesAt(now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shares.isNotEmpty) ...[
          EmdSection(w.familySharedWithYou),
          EmdRings([for (final s in shares) _share(context, s)]),
        ],
        if (roles.isNotEmpty) ...[
          EmdSection(w.familyNomineeFor),
          EmdRings([for (final r in roles) _role(context, r, now)]),
          const Gap.slab(),
          // For a lawyer to confirm: what a nominee can do.
          Words.small(w.familyNomineeCan, center: true),
        ],
      ],
    );
  }

  RingItem _share(BuildContext context, IncomingShare s) {
    final w = context.words, until = w.familyLookUntil(context.untilDay(s.endsAt));
    return personRing(
      s.ownerName,
      sub: until,
      say: '${s.ownerName}, $until',
      onPressed: () => context.open('familyMember', {'id': s.id}),
    );
  }

  RingItem _role(BuildContext context, NomineeRole r, DateTime now) {
    final w = context.words, id = r.authorisationId, end = r.authorisedUntil;
    final left = end == null ? null : context.leftUntil(end, now: now, byHours: true);
    final state = switch ((id, left)) {
      (null, _) => w.familyNoRequest,
      (_, null) => w.familyConsentOver,
      (_, final left?) => w.familyConsentLeft(left.number, left.unit),
    };
    return personRing(
      r.patientName,
      sub: state,
      tone: left == null ? RingPart.done : RingPart.late,
      say: w.familySayRole(r.patientName, state),
      onPressed: () =>
          id == null ? context.sheet<void>((_) => NomineeSheet(r)) : context.open('emergencyAuth', {'id': id}),
    );
  }
}
