import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/log.dart';
import '../../../shared/role.dart';
import '../group_controller.dart';

Obj ruleObj(RuleMode m) => switch (m) {
  RuleMode.locked => Obj.lock,
  RuleMode.usual => Obj.unlock,
  RuleMode.open => Obj.shop,
};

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
    final by = seatOf(RoleScope.of(context)).person;
    await attempt(
      () => ref.read(rulesProvider.notifier).want(r.name, value, by: by),
      log: (LogKind.money, w.logRule(w.chainRule(r.name.name), ruleValue(context, r.name, value))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, r = ref.watch(rulesProvider).requireValue.firstWhere((r) => r.name == widget.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(w.chainModeName(r.mode.name), obj: ruleObj(r.mode), sub: w.chainModeWhat(r.mode.name)),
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
        if (r.wants case final wish?)
          _WishCard(r, wish)
        else
          EmdButton.secondary(w.chainChange, wide: true, onPressed: busy ? null : () => _change(r)),
      ],
    );
  }
}

/// A change that waits. Somebody else than the one who asked answers it.
class _WishCard extends ConsumerStatefulWidget {
  const _WishCard(this.rule, this.wish);
  final Rule rule;
  final Wish wish;

  @override
  ConsumerState<_WishCard> createState() => _WishCardState();
}

class _WishCardState extends ConsumerState<_WishCard> with Busy {
  Future<void> _answer(String me, {required bool yes}) async {
    final w = context.words, r = widget.rule, value = ruleValue(context, r.name, widget.wish.value);
    final ok = await attempt(
      () => ref.read(rulesProvider.notifier).answer(r.name, yes: yes, by: me),
      log: (LogKind.money, w.logSaid(yes ? 'yes' : 'no', '${w.chainRule(r.name.name)}, $value')),
    );
    if (!ok || !mounted) return;
    context.toast(yes ? w.chainCounts(value) : w.chainStays(ruleValue(context, r.name, r.group)));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, me = seatOf(RoleScope.of(context)).person, wish = widget.wish, mine = wish.by == me;
    final value = ruleValue(context, widget.rule.name, wish.value);
    return EmdSlab.pad(
      children: [
        EmdRow(
          mine ? w.chainYouWant(value) : w.chainWants(wish.by, value),
          lead: EmdAvatar(initialsOf(wish.by)),
          sub: mine ? w.chainSomebodyElse : null,
        ),
        const Gap(),
        if (mine)
          EmdButton.secondary(w.chainTakeBack, wide: true, onPressed: busy ? null : () => _answer(me, yes: false))
        else
          EmdButtons([
            EmdButton.secondary(w.no, onPressed: busy ? null : () => _answer(me, yes: false)),
            EmdButton(w.yes, onPressed: busy ? null : () => _answer(me, yes: true)),
          ]),
      ],
    );
  }
}
