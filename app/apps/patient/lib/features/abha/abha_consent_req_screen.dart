import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/consent_language.dart';
import '../../shared/or_gone.dart';
import 'consents_controller.dart';
import 'widgets/answer_foot.dart';
import 'widgets/ask_body.dart';
import 'widgets/consent_gone.dart';

/// One request: read it, take away what they need not see, then deny or approve.
class AbhaConsentReqScreen extends ConsumerWidget {
  const AbhaConsentReqScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = ref.watch(consentRequestProvider(id)).orGone(leaving: ref.watch(consentAnswerProvider(id)));
    return ConsentPage(
      (context, language) => EmdPage(
        head: EmdHead(context.words.abhaConsentRequest, leading: const BackKey(), trailing: [language]),
        foot: request.hasValue ? AnswerFoot(request.requireValue) : null,
        children: [
          AsyncView(
            request,
            onRetry: () => ref.invalidate(consentRequestProvider(id)),
            refused: (code) =>
                code == 'request_gone' ? ConsentGone(context.words.abhaConsentRequestGone) : noAbhaView(context, code),
            builder: (context, request) => AskBody(request),
          ),
        ],
      ),
    );
  }
}
