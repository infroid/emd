import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/consent_language.dart';
import '../../shared/consent_picture.dart';
import '../../shared/or_gone.dart';
import 'consents_controller.dart';
import 'widgets/consent_details.dart';
import 'widgets/consent_gone.dart';
import 'widgets/opened_log.dart';
import 'widgets/report_sheet.dart';
import 'widgets/stop_foot.dart';

/// Who can read what, until when, what they opened, and the way to stop it.
class AbhaConsentDetailScreen extends ConsumerWidget {
  const AbhaConsentDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stopping = ref.watch(consentAnswerProvider(id));
    final consent = ref.watch(consentProvider(id)).orGone(leaving: stopping), endsAt = consent.value?.endsAt;
    // it can run out while someone looks at it
    final over = endsAt != null && !stopping && ref.watch(nowProvider.select((now) => !endsAt.isAfter(now)));
    return ConsentPage(
      (context, language) => EmdPage(
        head: EmdHead(context.words.consent, leading: const BackKey(), trailing: [language]),
        foot: over || !consent.hasValue ? null : StopFoot(consent.requireValue),
        children: [
          if (over)
            ConsentGone(context.words.abhaConsentInactive)
          else
            AsyncView(
              consent,
              onRetry: () => ref.invalidate(consentProvider(id)),
              refused: (code) =>
                  code == 'consent_gone' ? ConsentGone(context.words.abhaConsentInactive) : noAbhaView(context, code),
              builder: (context, consent) => _Body(consent),
            ),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.consent);
  final Consent consent;

  @override
  Widget build(BuildContext context) {
    final w = context.words, facts = ConsentFacts.given(consent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConsentPicture(facts),
        OpenedLog(consent),
        const Gap(),
        ConsentChecked(consent.to),
        EmdButton.quiet(
          w.abhaConsentReportMisuse,
          small: true,
          icon: EmdIcons.flag,
          onPressed: () => reportConsent(context, consent.artefactId, running: true),
        ),
        ConsentDetails(facts, id: consent.id),
      ],
    );
  }
}
