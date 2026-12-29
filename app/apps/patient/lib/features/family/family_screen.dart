import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/visit_words.dart';
import 'family_words.dart';
import 'widgets/nominee_sheet.dart';
import 'widgets/person_rings.dart';

/// The one page of the app with other people on it. First who looks after this person, then whom they help. Everywhere else the app is about
/// the person who is signed in and nobody else.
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
              const Gap.group(),
              const _Rest([]),
            ]
          : [
              AsyncView(
                carers,
                part: true,
                rows: 1,
                onRetry: () => ref.invalidate(carersProvider),
                builder: (_, carers) => CarerRings(carers),
              ),
              AsyncView(
                people,
                part: true,
                rows: 2,
                onRetry: () => ref.invalidate(caredPeopleProvider),
                builder: (_, people) => HelpedRings(people, family: family.value, now: now),
              ),
              const Gap.group(),
              AsyncView(
                family,
                part: true,
                rows: 1,
                onRetry: () => ref.invalidate(familyProvider),
                builder: (_, family) => _Rest(family.nomineeRoles.where((r) => !r.runsAt(now)).toList()),
              ),
            ],
    );
  }
}

/// What asks for nothing today: who named this person as nominee, and the ABHA of their children.
class _Rest extends StatelessWidget {
  const _Rest(this.roles);
  final List<NomineeRole> roles;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSlab(
      children: [
        // For a lawyer to confirm: what a nominee can do. The sheet says it.
        for (final r in roles)
          EmdRow(
            w.familyNomineeOf(callName(r.patientName)),
            lead: EmdAvatar(initialsOf(r.patientName), pic: pictureOf(r.patientName)),
            sub: r.authorisationId == null ? w.familyNoRequest : w.familyConsentOver,
            onPressed: () => switch (r.authorisationId) {
              null => context.sheet<void>((_) => NomineeSheet(r)),
              final id => context.open('emergencyAuth', {'id': id}),
            },
          ),
        EmdRow(w.familyChildAbha, obj: Obj.abha, onPressed: () => context.open('abhaDependents')),
      ],
    );
  }
}
