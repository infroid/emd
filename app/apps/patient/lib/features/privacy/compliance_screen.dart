import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import 'compliance_controller.dart';
import 'widgets/rule_sheet.dart';

/// Which laws do we build for, and what do they give me?
class ComplianceScreen extends StatefulWidget {
  const ComplianceScreen({super.key});

  @override
  State<ComplianceScreen> createState() => _ComplianceScreenState();
}

class _ComplianceScreenState extends State<ComplianceScreen> {
  var _topic = RuleTopic.privacy;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.privacyRules, leading: const BackKey()),
      children: [
        EmdMoment(w.privacyRulesNot, obj: Obj.scales, small: true),
        const Gap.group(),
        EmdKeys([
          for (final t in RuleTopic.values)
            KeyItem(
              w.privacyRuleTopic(t.name),
              obj: t.obj,
              on: t == _topic,
              onPressed: () => setState(() => _topic = t),
            ),
        ]),
        const Gap.group(),
        EmdSlab(
          label: w.privacyRuleTopic(_topic.name),
          children: [
            for (final r in rules.where((r) => r.topic == _topic))
              EmdRow(w.privacyRuleName(r.name), sub: w.privacyRuleSay(r.name), onPressed: () => showRule(context, r)),
          ],
        ),
        EmdSection(w.privacyYouCan),
        EmdSlab(
          children: [
            EmdRow(w.privacyWhoSaw, obj: Obj.seen, onPressed: () => context.open('accessLog')),
            EmdRow(w.privacyRights, obj: Obj.scales, onPressed: () => context.open('dataRights')),
            EmdRow(w.privacyComplain, obj: Obj.letter, onPressed: () => context.open('grievance')),
          ],
        ),
      ],
    );
  }
}
