import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'family_words.dart';
import 'widgets/nominee_sheet.dart';

/// Two different things side by side: records someone lets the person look at, and people who named them as nominee, where a hospital
/// gets the records and never the person. Nothing here invites, asks for or extends access.
class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdPage(
    head: EmdHead(context.words.familyTitle, leading: const BackKey()),
    children: [
      AsyncView(
        ref.watch(familyProvider),
        onRetry: () => ref.invalidate(familyProvider),
        builder: (_, family) => _People(family),
      ),
    ],
  );
}

class _People extends ConsumerWidget {
  const _People(this.family);
  final Family family;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, roles = family.nomineeRoles, now = ref.watch(nowProvider);
    final shares = family.shares.where((s) => s.endsAt.isAfter(now)).toList();
    if (shares.isEmpty && roles.isEmpty) {
      return EmdEmpty(w.familyNobody, obj: Obj.people, words: w.familyNobodyWhy);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shares.isNotEmpty) ...[
          EmdSection(w.familySharedWithYou, first: true),
          EmdRings(
            [for (final s in shares) _share(context, s)],
            columns: shares.length == 1 ? 1 : 2,
            size: shares.length == 1 ? 148 : 112,
          ),
        ],
        if (roles.isNotEmpty) ...[
          EmdSection(w.familyNomineeFor, first: shares.isEmpty),
          EmdRings([for (final r in roles) _role(context, r, now)], columns: 2, size: 112),
          const Gap.slab(),
          // For a lawyer to confirm: what a nominee can do.
          Words.small(w.familyNomineeCan, center: true),
        ],
      ],
    );
  }

  RingItem _person(
    String name, {
    required String sub,
    RingPart tone = RingPart.done,
    required String say,
    required VoidCallback onPressed,
  }) {
    final face = pictureOf(name);
    return RingItem(
      name,
      sub: sub,
      obj: face,
      number: face == null ? initialsOf(name) : null,
      tone: tone,
      say: say,
      onPressed: onPressed,
    );
  }

  RingItem _share(BuildContext context, IncomingShare s) {
    final w = context.words, until = w.familyLookUntil(context.untilDay(s.endsAt));
    return _person(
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
    return _person(
      r.patientName,
      sub: state,
      tone: left == null ? RingPart.done : RingPart.late,
      say: w.familySayRole(r.patientName, state),
      onPressed: () =>
          id == null ? context.sheet<void>((_) => NomineeSheet(r)) : context.open('emergencyAuth', {'id': id}),
    );
  }
}
