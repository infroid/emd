import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'group_controller.dart';

/// The rules of the group: which ones are locked, and where a branch goes its own way.
class ChRulesScreen extends ConsumerStatefulWidget {
  const ChRulesScreen({super.key});

  @override
  ConsumerState<ChRulesScreen> createState() => _ChRulesScreenState();
}

class _ChRulesScreenState extends ConsumerState<ChRulesScreen> {
  RuleName? _picked;

  static const _branches = ['Pune', 'Nashik', 'Nagpur'];

  static Obj obj(RuleMode m) => switch (m) {
    RuleMode.locked => Obj.lock,
    RuleMode.usual => Obj.unlock,
    RuleMode.open => Obj.shop,
  };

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
                obj: obj(r.mode),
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

/// "7 days", "2 people": the number with its word, where it needs one.
String ruleValue(BuildContext context, RuleName name, String value) => switch (name) {
  RuleName.revisit || RuleName.dues => context.words.chainDays(int.parse(value)),
  RuleName.refund => context.words.chainPeople(int.parse(value)),
  _ => value,
};

/// One rule: what the group says, what each branch says, and a change that needs a second person.
class RuleView extends ConsumerStatefulWidget {
  const RuleView(this.name, {super.key});
  final RuleName name;

  @override
  ConsumerState<RuleView> createState() => _RuleViewState();
}

class _RuleViewState extends ConsumerState<RuleView> with Busy {
  /// The preview counts the last thirty days, so that nobody is surprised by the extra work.
  Future<void> _change(Rule r) async {
    final w = context.words;
    final options = switch (r.name) {
      RuleName.discount => const ['5%', '8%', '10%', '15%'],
      RuleName.refund => const ['1', '2'],
      RuleName.revisit || RuleName.dues => const ['3', '7', '10', '15'],
      RuleName.advance => const ['₹5,000', '₹10,000', '₹15,000'],
      RuleName.fee => const ['₹300 to ₹800', '₹400 to ₹1,000'],
      RuleName.drawer => const ['₹20,000', '₹50,000'],
    };
    final value = await context.askOne(
      w.chainRule(r.name.name),
      options,
      say: (v) => ruleValue(context, r.name, v),
      chosen: r.group,
    );
    if (value == null || value == r.group || !mounted) return;
    await attempt(() => ref.read(rulesProvider.notifier).want(r.name, value));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, r = ref.watch(rulesProvider).requireValue.firstWhere((r) => r.name == widget.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(w.chainModeName(r.mode.name), obj: _ChRulesScreenState.obj(r.mode), sub: w.chainModeWhat(r.mode.name)),
        const Gap(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.chainGroup, ruleValue(context, r.name, r.group)),
              for (final MapEntry(:key, :value) in r.own.entries)
                FactLine(key, ruleValue(context, r.name, value), r.mode == RuleMode.usual ? Tone.warn : Tone.plain),
            ]),
          ],
        ),
        const Gap(),
        if (r.wants != null)
          EmdNote(
            w.chainPreview(41),
            title: '${ruleValue(context, r.name, r.wants!)}, ${w.chainSecond}',
            tone: Tone.warn,
          )
        else
          EmdButton.secondary(w.chainChange, wide: true, onPressed: busy ? null : () => _change(r)),
      ],
    );
  }
}
