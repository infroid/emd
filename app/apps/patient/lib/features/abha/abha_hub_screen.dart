import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/id_card.dart';
import 'widgets/why_abha.dart';
import 'widgets/with_abha.dart';

/// The card and everything that hangs on it. For somebody without an ABHA: what it is good for, and the way to get one.
class AbhaHubScreen extends ConsumerWidget {
  const AbhaHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final abha = ref.watch(abhaProvider), none = abha.value != null && abha.value!.account == null;
    return ReadInEither((context, languageKey) {
      final w = context.words;
      return EmdPage(
        head: EmdHead(w.abhaTitle, leading: const BackKey(), trailing: [languageKey]),
        foot: none
            ? EmdFoot(
                note: w.abhaFree,
                children: [EmdButton(w.abhaCreateOrLink, onPressed: () => context.open('abhaCreate'))],
              )
            : null,
        children: [
          AsyncView(
            abha,
            onRetry: () => ref.invalidate(abhaProvider),
            builder: (_, all) => switch (all.account) {
              final account? => _Linked(account, all),
              null => const WhyAbha(),
            },
          ),
        ],
      );
    });
  }
}

class _Linked extends ConsumerWidget {
  const _Linked(this.account, this.all);
  final AbhaAccount account;
  final AbhaOverview all;

  /// The helpline of ABDM. For the owner to confirm before the app goes out.
  static const _helpline = '14477';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IdCard(account, onPressed: () => context.open('abhaCard')),
        const Gap.slab(),
        if (account.status == AbhaStatus.deactivated) ...[const PausedNote(), const Gap.slab()],
        EmdKeys.big(_ways(context)),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(w.abhaProfile, obj: Obj.abha, onPressed: () => context.open('abhaProfile')),
            EmdRow(
              w.abhaHelpline,
              obj: Obj.phone,
              value: _helpline,
              acts: true,
              onPressed: () => unawaited(ref.read(phoneToolsProvider).call(_helpline)),
            ),
          ],
        ),
      ],
    );
  }

  List<KeyItem> _ways(BuildContext context) {
    final w = context.words, waiting = all.waitingRequestCount;
    KeyItem way(String screen, Obj obj, String label, {String? say, String? sub}) => KeyItem(
      label,
      obj: obj,
      say: say,
      sub: sub,
      news: sub != null,
      tone: Tone.warn,
      onPressed: () => context.open(screen),
    );
    return [
      way('abhaScan', Obj.scan, w.abhaCheckIn, say: w.abhaCheckInSay),
      way('abhaRecords', Obj.records, w.abhaLinkedRecords, say: w.abhaLinkedRecordsSay(all.recordCount)),
      way(
        'abhaConsent',
        Obj.key,
        w.abhaAsks,
        say: w.abhaAsksSay(waiting),
        sub: waiting > 0 ? w.abhaAsksWaiting(waiting) : null,
      ),
      way('abhaFacilities', Obj.hospital, w.abhaPlaces, say: w.abhaPlacesSay(all.facilityCount)),
      way('abhaDependents', Obj.child, w.abhaChildren, say: w.abhaChildrenSay),
      way('abhaEmergency', Obj.lock, w.abhaUrgentAccess),
    ];
  }
}
