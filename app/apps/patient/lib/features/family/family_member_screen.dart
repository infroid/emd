import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'family_controller.dart';
import 'family_words.dart';
import 'widgets/share_ended.dart';

/// Who shares what with the person, and until when, before anything of it is opened.
class FamilyMemberScreen extends ConsumerWidget {
  const FamilyMemberScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, found = ref.watch(incomingShareProvider(id)), share = found.value;
    return EmdPage(
      head: EmdHead(w.familySharedWithYou, leading: const BackKey()),
      foot: share == null
          ? null
          : EmdFoot(
              children: [
                EmdButton(
                  w.familyView(firstName(share.ownerName)),
                  onPressed: () => context.open('sharedRecords', {'id': id}),
                ),
                EmdButton.quiet(w.familyBack, onPressed: context.toOwnProfile),
              ],
            ),
      children: [
        AsyncView(
          found,
          onRetry: () => ref.invalidate(familyProvider),
          builder: (_, share) => share == null ? const ShareEnded() : _Share(share),
        ),
      ],
    );
  }
}

class _Share extends ConsumerWidget {
  const _Share(this.share);
  final IncomingShare share;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, s = share, name = s.ownerName, now = ref.watch(nowProvider);
    final me = ref.watch(personProvider).value?.name ?? '', left = context.leftUntil(s.endsAt, now: now)!;
    final papers = s.recordKinds.any((k) => k != RecordKind.prescription);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWay(
          at: 1,
          ride: Obj.records,
          from: WayEnd(name, initials: initialsOf(name), pic: pictureOf(name)),
          to: WayEnd(w.familyYou, initials: initialsOf(me), pic: pictureOf(me)),
          label: w.familySayShares(name),
        ),
        const Gap(),
        Words.title(w.familyLookOnly, center: true),
        Words(w.familyCanEnd(firstName(name)), tone: Tone.muted, center: true),
        const Gap.group(),
        EmdRings([
          RingItem(
            w.familyUntil(context.untilDay(s.endsAt)),
            number: left.number,
            unit: left.unit,
            fill: RingShare(shareLeft(s.startedOn.at(0), s.endsAt, now)),
            say: w.familySayLeft(left.number, left.unit, context.say.dayTime(s.endsAt)),
          ),
          if (papers) RingItem(w.familyRecords, obj: Obj.records),
          if (s.recordKinds.contains(RecordKind.prescription)) RingItem(w.familyMedicineList, obj: Obj.pillbottle),
        ]),
        const Gap.group(),
        EmdMore(
          w.familyDetails,
          children: [
            EmdFactLines([
              FactLine(w.familySharedBy, name),
              FactLine(w.familyIncludes, context.kindsOf(s)),
              FactLine(w.familyStarted, context.say.date(s.startedOn, year: true)),
              FactLine(w.familyEnds, context.say.dayTime(s.endsAt)),
            ]),
          ],
        ),
      ],
    );
  }
}
