import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'notice_controller.dart';
import 'widgets/notice_view.dart';
import 'widgets/terms_view.dart';

/// What does the app do with my data, and what did I agree to? Read before signing in too, and in either language.
class PrivacyNoticeScreen extends ConsumerStatefulWidget {
  const PrivacyNoticeScreen({super.key, this.tab});

  /// `terms`. Anything else: the privacy notice.
  final String? tab;

  @override
  ConsumerState<PrivacyNoticeScreen> createState() => _PrivacyNoticeScreenState();
}

class _PrivacyNoticeScreenState extends ConsumerState<PrivacyNoticeScreen> {
  late var _kind = widget.tab == 'terms' ? NoticeKind.termsOfUse : NoticeKind.privacyNotice;

  Future<void> _read(BuildContext context) async {
    final phone = ref.read(phoneToolsProvider), language = Localizations.localeOf(context).languageCode;
    ref.invalidate(noticeVersionsProvider);
    try {
      final text = await ref.read(textInForceProvider(_kind).future);
      final address = text == null ? null : addressIn(text, language);
      if (address == null) throw const ServerDown();
      await phone.openPage(address);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context) => ReadInEither((context, languageKey) {
    final w = context.words, terms = _kind == NoticeKind.termsOfUse;
    // watched for both texts: a text that nobody watches is let go of before "Read the full terms" has it
    final version = ref.watch(textInForceProvider(_kind)).value?.version;
    return EmdPage(
      head: EmdHead(w.privacyNoticeTitle, leading: const BackKey(), trailing: [languageKey]),
      foot: terms
          ? EmdFoot(
              note: w.privacyTermsLaw,
              children: [EmdButton.secondary(w.privacyTermsFull, onPressed: () => _read(context))],
            )
          : null,
      children: [
        EmdSeg(
          label: w.privacyNoticeWhich,
          options: [(NoticeKind.privacyNotice, w.privacyTitle), (NoticeKind.termsOfUse, w.privacyNoticeTerms)],
          chosen: _kind,
          onChanged: (kind) => setState(() => _kind = kind),
        ),
        const Gap(),
        if (terms)
          const TermsView()
        else
          NoticeView(signedIn: ref.watch(sessionProvider) != null, version: version, onRead: () => _read(context)),
      ],
    );
  });
}
