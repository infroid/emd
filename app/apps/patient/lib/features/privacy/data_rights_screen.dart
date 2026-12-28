import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/data_copy.dart';
import '../../shared/delete_account.dart';
import 'widgets/correct_sheet.dart';
import 'widgets/held_sheet.dart';
import 'widgets/nominee_sheet.dart';
import 'widgets/requests.dart';

/// What the law lets a person do with their data, and what they have asked for so far.
class DataRightsScreen extends ConsumerWidget {
  const DataRightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words,
        rights = ref.watch(dataRightsProvider),
        officer = ref.watch(grievanceOfficerProvider).value;
    return EmdPage(
      head: EmdHead(w.privacyRights, leading: const BackKey()),
      children: [
        AsyncView(
          rights,
          onRetry: () => ref.invalidate(dataRightsProvider),
          part: true,
          rows: 1,
          builder: (_, rights) => Requests(rights.requests),
        ),
        Words(w.privacyRightsFree, tone: Tone.muted, center: true),
        const Gap.slab(),
        EmdKeys.big(_keys(context, ref, rights.value?.nominee)),
        const Gap.group(),
        EmdSlab(
          children: [
            EmdRow(w.privacyNotice, obj: Obj.shield, onPressed: () => context.open('privacyNotice')),
            EmdRow(
              w.privacyComplain,
              obj: Obj.letter,
              sub: officer == null ? null : w.privacyAnswerIn(officer.answerWithinDays),
              onPressed: () => context.open('grievance'),
            ),
          ],
        ),
      ],
    );
  }

  List<KeyItem> _keys(BuildContext context, WidgetRef ref, DataNominee? nominee) {
    final w = context.words, name = nominee?.name ?? w.privacyNomineeNone;
    return [
      KeyItem(
        w.privacySee,
        obj: Obj.records,
        sub: w.privacySeeWhat,
        say: w.privacySaySee,
        onPressed: () => context.sheet<void>((_) => const HeldSheet()),
      ),
      KeyItem(
        w.privacyDownload,
        obj: Obj.pdf,
        sub: w.privacyDownloadIn,
        say: w.privacySayDownload,
        onPressed: () => unawaited(askForDataCopy(context, ref, DataCopyKind.download)),
      ),
      KeyItem(
        w.privacyCorrect,
        obj: Obj.idcard,
        sub: w.privacyCorrectWhat,
        onPressed: () => context.sheet<void>((_) => const CorrectSheet()),
      ),
      KeyItem(w.privacyWithdraw, obj: Obj.key, sub: w.privacyWithdrawWhat, onPressed: () => context.open('privacy')),
      KeyItem(
        w.privacyNominee,
        obj: Obj.people,
        sub: name,
        say: w.privacySayNominee(name),
        onPressed: () => context.sheet<void>((_) => const NomineeSheet()),
      ),
      KeyItem(
        w.privacyErase,
        obj: Obj.bin,
        sub: w.privacyEraseWhat,
        tone: Tone.bad,
        say: w.privacySayErase,
        onPressed: () => askDeleteAccount(context),
      ),
    ];
  }
}
