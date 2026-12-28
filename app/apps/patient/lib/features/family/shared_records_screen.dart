import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/record_words.dart';
import 'family_controller.dart';
import 'family_words.dart';
import 'widgets/share_ended.dart';

/// Someone else's records, to look at only: no row does anything. Whose they are and until when stands in the head, which never scrolls
/// away, and once the time is over nothing of them stays on the screen.
class SharedRecordsScreen extends ConsumerWidget {
  const SharedRecordsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = ref.watch(nowProvider);
    final shown = ref.watch(sharedRecordsProvider(id)).whenData((s) => s.share.endsAt.isAfter(now) ? s : null);
    final share = shown.value?.share, name = share?.ownerName ?? '';
    return EmdPage(
      head: EmdHead(
        share == null ? w.familySharedWithYou : w.familyRecordsOf(firstName(name)),
        sub: share == null ? null : w.familyCopyUntil(context.untilDay(share.endsAt)),
        leading: const BackKey(),
        trailing: [if (share != null) EmdAvatar(initialsOf(name), pic: pictureOf(name))],
      ),
      foot: share == null
          ? null
          : EmdFoot(children: [EmdButton.secondary(w.familyBack, onPressed: context.toOwnProfile)]),
      children: [
        AsyncView(
          shown,
          onRetry: () => ref.invalidate(sharedRecordsProvider(id)),
          refused: (code) => code == 'share_ended' || code == 'not_found' ? const ShareEnded() : null,
          builder: (_, shared) => shared == null ? const ShareEnded() : _Shared(shared),
        ),
      ],
    );
  }
}

class _Shared extends StatelessWidget {
  const _Shared(this.shared);
  final SharedRecords shared;

  @override
  Widget build(BuildContext context) {
    final w = context.words, share = shared.share, records = shared.records, medicines = shared.medicines;
    if (records.isEmpty && medicines.isEmpty) return EmdEmpty(w.familyNothingYet, obj: Obj.records);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (records.isNotEmpty)
          EmdSlab(
            label: w.familyRecords,
            children: [
              for (final r in records) EmdRow(r.title, obj: recordKindObj(r.kind), end: context.leafOfDay(r.date)),
            ],
          ),
        if (medicines.isNotEmpty) ...[
          EmdSection(w.familyMedicines, first: records.isEmpty),
          EmdSlab(
            children: [
              // as it was written down for the owner, so nothing is translated or added
              for (final m in medicines) EmdRow('${m.name} ${m.strength}', sub: m.directions, obj: Obj.pillbottle),
            ],
          ),
        ],
        const Gap(),
        EmdMore(
          w.familyDetails,
          children: [
            EmdFactLines([
              FactLine(w.familySharedBy, share.ownerName),
              FactLine(w.familyIncludes, context.kindsOf(share)),
              FactLine(w.familyEnds, context.say.dayTime(share.endsAt)),
              for (final r in records) FactLine(r.title, '${r.source}\n${context.say.date(r.date, year: true)}'),
            ]),
          ],
        ),
      ],
    );
  }
}
