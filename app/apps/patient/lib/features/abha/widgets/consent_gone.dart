import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Without an ABHA in use nobody can ask, and nobody can read. Null: the refusal says something else.
Widget? noAbhaView(BuildContext context, String code) => switch (code) {
  'abha_not_linked' || 'abha_deactivated' => EmdEmpty(
    context.words.abhaConsentLinkFirst,
    obj: Obj.lock,
    action: context.words.abhaConsentLink,
    onAction: () => context.open('abhaHub'),
  ),
  _ => null,
};

/// It was answered, stopped or withdrawn, perhaps on another phone, or it has run out.
class ConsentGone extends StatelessWidget {
  const ConsentGone(this.words, {super.key});
  final String words;

  @override
  Widget build(BuildContext context) => EmdEmpty(
    words,
    obj: Obj.lock,
    action: context.words.abhaConsentSeeAll,
    onAction: () {
      if (!context.backTo('abhaConsent')) context.swap('abhaConsent', {'tab': 'history'});
    },
  );
}
