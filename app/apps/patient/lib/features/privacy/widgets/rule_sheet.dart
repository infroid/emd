import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../compliance_controller.dart';

/// What one law is and what it asks for, and where the app does it.
Future<void> showRule(BuildContext context, Rule rule) async {
  final go = await context.sheet<void Function(BuildContext)>((_) => _RuleSheet(rule));
  if (go != null && context.mounted) go(context);
}

class _RuleSheet extends ConsumerWidget {
  const _RuleSheet(this.rule);
  final Rule rule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, id = rule.name, opens = rule.opens;
    return EmdSheet(
      title: w.privacyRuleName(id),
      sub: w.privacyRuleFull(id),
      foot: [
        if (opens != null)
          EmdButton(w.privacyRuleDo(id), onPressed: () => _leave(context, (page) => _open(page, opens))),
        if (rule.hasConsentRecord) _record(context, ref),
      ],
      children: [
        Words(w.privacyRuleWhat(id)),
        const Gap(),
        Words(w.privacyRuleAsksFor, strong: true),
        const Gap.s(),
        EmdPoints([for (final ask in w.privacyRuleAsks(id).split('\n')) (EmdIcons.check2, ask)]),
        const Gap(),
        Words.small(w.privacyRuleNoProof),
      ],
    );
  }

  void _leave(BuildContext context, void Function(BuildContext page) go) => context.closeSheet(go);

  /// The first tab of the bar below is no page to lie on top of this one.
  void _open(BuildContext page, String name) => name == 'doctors' ? page.start(name) : page.open(name);

  Widget _record(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(consentsProvider).value?.firstOrNull;
    return EmdButton.quiet(
      context.words.privacyRuleConsent,
      onPressed: () => _leave(
        context,
        (page) => consent == null
            ? page.open('abhaConsent')
            : page.open('consentArtefact', {'id': consent.id, 'kind': 'consent'}),
      ),
    );
  }
}
