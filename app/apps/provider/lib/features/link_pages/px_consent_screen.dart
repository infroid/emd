import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'patient_language.dart';
import 'sharing_words.dart';
import 'widgets/consent_switches.dart';
import 'widgets/no_visit.dart';
import 'widgets/share_sheet.dart';

/// Who can see the patient's records because of this visit, until when, and the way to end it. The wording is for a lawyer to confirm.
class PxConsentScreen extends ConsumerWidget {
  const PxConsentScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(myVisitSharingProvider(id));
    return PatientPage((context, languageKey) {
      return EmdPage(
        head: EmdHead(
          context.words.linkPagesWhoCanSee,
          leading: BackKey(onPressed: () => context.backToVisit(id)),
          trailing: [languageKey],
        ),
        children: [
          AsyncView(
            loaded,
            onRetry: () => ref.invalidate(myVisitSharingProvider(id)),
            refused: (code) => noVisit(context, code),
            builder: (context, sharing) => _Sharing(id, sharing),
          ),
        ],
      );
    });
  }
}

class _Sharing extends StatelessWidget {
  const _Sharing(this.visitId, this.sharing);
  final String visitId;
  final MyVisitSharing sharing;

  @override
  Widget build(BuildContext context) {
    final w = context.words, shares = sharing.shares;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shares.isEmpty)
          EmdEmpty(w.linkPagesNobody, obj: Obj.lock, words: w.linkPagesNobodyNote)
        else ...[
          EmdRings([for (final s in shares) _ring(context, s)], columns: 2, size: 132),
          const Gap.group(),
          EmdSlab(
            children: [
              EmdRow(
                w.linkPagesWhoSaw,
                obj: Obj.seen,
                sub: _lastSeen(context),
                onPressed: () => context.sheet<void>((_) => _SeenSheet(shares)),
              ),
            ],
          ),
        ],
        EmdSection(w.linkPagesIfYouAgree),
        ConsentSwitches(visitId, sharing.followUp),
      ],
    );
  }

  RingItem _ring(BuildContext context, MyVisitShare s) => RingItem(
    s.recipient,
    obj: s.obj,
    fill: RingShare(s.leftAt(context.say.now)),
    sub: context.untilOf(s),
    onPressed: () => context.sheet<void>((_) => ShareSheet(visitId, s)),
  );

  /// When somebody opened something last.
  String _lastSeen(BuildContext context) {
    final times = [for (final s in sharing.shares) ?s.lastUsedAt]..sort();
    return times.isEmpty ? context.words.linkPagesNeverOpened : context.say.dayTime(times.last);
  }
}

/// The last time each of them opened something. The server knows no more than that.
class _SeenSheet extends StatelessWidget {
  const _SeenSheet(this.shares);
  final List<MyVisitShare> shares;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.linkPagesWhoSaw,
      sub: w.linkPagesLastTimeOnly,
      foot: [EmdButton.secondary(w.linkPagesClose, onPressed: context.closeSheet<void>)],
      children: [for (final s in shares) EmdRow(s.recipient, obj: s.obj, sub: context.lastUsedOf(s))],
    );
  }
}
