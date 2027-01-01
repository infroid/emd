import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'group_controller.dart';
import 'widgets/rule_view.dart';

/// The rules of the group: which ones are locked, and where a branch goes its own way.
class ChRulesScreen extends ConsumerStatefulWidget {
  const ChRulesScreen({super.key});

  @override
  ConsumerState<ChRulesScreen> createState() => _ChRulesScreenState();
}

class _ChRulesScreenState extends ConsumerState<ChRulesScreen> {
  RuleName? _picked;

  static const _branches = ['Pune', 'Nashik', 'Nagpur'];

  void _open(Rule r) {
    if (context.wide) return setState(() => _picked = r.name);
    context.sheet<void>(
      (context) => EmdSheet(title: context.words.chainRule(r.name.name), children: [RuleView(r.name)]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.chainRules,
      root: true,
      value: ref.watch(rulesProvider),
      retry: () => ref.invalidate(rulesProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.chainNoRules, obj: Obj.rulebook)]),
          ];
        }
        final now = all.where((r) => r.name == _picked).firstOrNull ?? all.first;
        return [
          Pane([
            EmdTable<Rule>(
              rows: all,
              isOpen: context.wide ? (r) => r == now : null,
              onOpen: _open,
              columns: [
                EmdCol(w.chainRuleHead, (r) => EmdCell(w.chainRule(r.name.name), strong: true), flex: 3),
                EmdCol(w.chainMode, (r) => EmdCell(w.chainModeName(r.mode.name))),
                EmdCol(w.chainGroup, (r) => EmdCell(ruleValue(context, r.name, r.group)), flex: 3),
                if (all.any((r) => r.wants != null))
                  EmdCol(
                    w.chainWanted,
                    (r) => EmdCell(
                      r.wants == null ? '' : ruleValue(context, r.name, r.wants!.value),
                      tone: Tone.warn,
                      strong: true,
                    ),
                    from: 620,
                  ),
                for (final b in _branches)
                  EmdCol(
                    b,
                    (r) => EmdCell(
                      r.own[b] == null ? '' : ruleValue(context, r.name, r.own[b]!),
                      tone: r.mode == RuleMode.usual ? Tone.warn : Tone.plain,
                    ),
                    from: 620,
                  ),
              ],
              row: (r) => EmdRow(
                w.chainRule(r.name.name),
                obj: ruleObj(r.mode),
                sub: r.wants != null
                    ? w.chainSecond
                    : r.mode == RuleMode.usual && r.own.isNotEmpty
                    ? w.chainOther(r.own.keys.first)
                    : null,
                subTone: Tone.warn,
                value: r.mode == RuleMode.open ? null : ruleValue(context, r.name, r.group),
                onPressed: () => _open(r),
              ),
            ),
          ], flex: 7),
          Pane([RuleView(now.name)], flex: 3, phone: false),
        ];
      },
    );
  }
}
