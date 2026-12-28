import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../notice_controller.dart';
import 'notice_sheet.dart';

/// The privacy notice in short: three questions with their answers behind them, and what the person can decide.
class NoticeView extends StatelessWidget {
  const NoticeView({super.key, required this.signedIn, required this.version, required this.onRead});

  /// Rights and consents belong to an account.
  final bool signedIn;

  /// Null: not known, for example offline.
  final String? version;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // for a lawyer to confirm: no sale and no advertising, now and with every processor
        EmdMoment(w.privacyNoticeNever, obj: Obj.shield, small: true),
        const Gap.group(),
        EmdKeys.big([
          for (final part in NoticePart.values)
            KeyItem(
              w.privacyNoticePart(part.name),
              obj: part.obj,
              // a sheet lies above this page, so it is told which language is read here
              onPressed: () => context.sheet<void>((_) => NoticeSheet(part, w)),
            ),
        ]),
        EmdSection(w.privacyNoticeChoices),
        EmdSlab(
          children: [
            if (signedIn) ...[
              EmdRow(w.privacyRights, obj: Obj.scales, onPressed: () => context.open('dataRights')),
              EmdRow(w.privacyNoticeWithdraw, obj: Obj.key, onPressed: () => context.open('privacy')),
            ],
            EmdRow(w.privacyComplain, obj: Obj.letter, onPressed: () => context.open('grievance')),
          ],
        ),
        const Gap(),
        Words.small(w.privacyNoticeAgain, center: true),
        if (version case final version?)
          Center(
            child: WordLink(
              w.privacyNoticeVersion(version),
              label: w.privacyNoticeSayVersion(version),
              onPressed: onRead,
            ),
          ),
      ],
    );
  }
}
