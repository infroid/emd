import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// One branch in counts. Head office sees no patient: names open only in the branch itself.
@immutable
class Branch {
  const Branch(
    this.id,
    this.name,
    this.visits,
    this.change,
    this.collected,
    this.out,
    this.ownRules,
    this.fortnight, {
    this.beds,
    this.asked = false,
    this.bedCount = 0,
    this.people = 0,
    this.billed = 0,
  });
  final String id, name;

  /// Yesterday, and in percent against the four same weekdays before.
  final int visits, change;

  /// Percent of what was billed.
  final int collected;

  /// Must-have items that are at zero.
  final int out;
  final int ownRules;

  /// Percent of the beds that are taken. Null: it has none.
  final int? beds;

  /// Percent collected on each of the last fourteen days.
  final List<double> fortnight;
  final bool asked;

  /// How many beds and how many people at work the branch has, and what it billed yesterday in rupees.
  final int bedCount, people, billed;

  /// What came in of it.
  int get took => billed * collected ~/ 100;

  bool get late => collected < 85;
  bool get news => (late || out >= 5) && !asked;

  Branch get ask => Branch(
    id,
    name,
    visits,
    change,
    collected,
    out,
    ownRules,
    fortnight,
    beds: beds,
    asked: true,
    bedCount: bedCount,
    people: people,
    billed: billed,
  );
}

final groupProvider = AsyncNotifierProvider<GroupKeeper, List<Branch>>(GroupKeeper.new);

class GroupKeeper extends SampleDesk<List<Branch>> {
  @override
  List<Branch> filled() => const [
    Branch(
      'pune',
      'Pune',
      412,
      5,
      89,
      3,
      4,
      [88, 90, 87, 89, 91, 90, 88, 86, 89, 90, 91, 88, 90, 89],
      beds: 79,
      bedCount: 80,
      people: 164,
      billed: 684000,
    ),
    Branch(
      'nashik',
      'Nashik',
      104,
      6,
      93,
      1,
      2,
      [90, 91, 92, 90, 93, 94, 92, 91, 93, 92, 94, 93, 92, 93],
      beds: 60,
      bedCount: 30,
      people: 58,
      billed: 172000,
    ),
    Branch(
      'nagpur',
      'Nagpur',
      86,
      -3,
      75,
      5,
      3,
      [89, 88, 90, 87, 88, 86, 87, 85, 86, 84, 83, 80, 77, 75],
      people: 21,
      billed: 61000,
    ),
  ];
  @override
  List<Branch> empty() => const [];

  Future<void> ask(String id) => change((all) => all.withOne((b) => b.id == id, (b) => b.ask));
}

/// Locked: the branch copies the group. Usual: the branch may change it. Open: each branch sets its own, inside limits.
enum RuleMode { locked, usual, open }

/// A change that one person at head office asked for. Another one has to say yes.
typedef Wish = ({String value, String by});

enum RuleName { discount, refund, fee, revisit, advance, dues, drawer }

@immutable
class Rule {
  const Rule(this.name, this.mode, this.group, this.own, {this.wants});
  final RuleName name;
  final RuleMode mode;
  final String group;

  /// What each branch has set, where it differs.
  final Map<String, String> own;

  /// Changed here, and waiting for a second person at head office.
  final Wish? wants;
  Rule want(Wish? wish) => Rule(name, mode, group, own, wants: wish);

  /// The change counts.
  Rule get changed => Rule(name, mode, wants?.value ?? group, own);
}

final rulesProvider = AsyncNotifierProvider<RulesKeeper, List<Rule>>(RulesKeeper.new);

class RulesKeeper extends SampleDesk<List<Rule>> {
  static const _other = 'Zubin Dastur';

  @override
  List<Rule> filled() => const [
    Rule(RuleName.discount, RuleMode.locked, '10%', {}, wants: (value: '8%', by: _other)),
    Rule(RuleName.refund, RuleMode.locked, '2', {}),
    Rule(RuleName.fee, RuleMode.open, '₹300 to ₹800', {'Pune': '₹700', 'Nashik': '₹500', 'Nagpur': '₹400'}),
    Rule(RuleName.revisit, RuleMode.usual, '7', {'Nagpur': '3'}),
    Rule(RuleName.advance, RuleMode.usual, '₹10,000', {'Pune': '₹15,000'}),
    Rule(RuleName.dues, RuleMode.usual, '7', {'Nashik': '10'}, wants: (value: '10', by: _other)),
    Rule(RuleName.drawer, RuleMode.open, '₹50,000', {'Pune': '₹40,000', 'Nashik': '₹20,000', 'Nagpur': '₹15,000'}),
  ];
  @override
  List<Rule> empty() => const [];

  Future<void> want(RuleName name, String value, {required String by}) =>
      change((all) => all.withOne((r) => r.name == name, (r) => r.want((value: value, by: by))));

  /// The answer of a second person. Whoever asked can only take it back.
  Future<void> answer(RuleName name, {required bool yes, required String by}) => change(
    (all) => all.withOne(
      (r) => r.name == name && r.wants != null,
      (r) => yes && r.wants!.by != by ? r.changed : r.want(null),
    ),
  );
}

/// The same thing under two names. Joined, the group can buy it once and compare its price.
typedef Twin = ({String id, String ours, String theirs, String branch, int ourPrice, int theirPrice, bool? same});

final twinsProvider = AsyncNotifierProvider<TwinsKeeper, List<Twin>>(TwinsKeeper.new);

class TwinsKeeper extends SampleDesk<List<Twin>> {
  @override
  List<Twin> filled() => const [
    (
      id: 't1',
      ours: 'Gloves, nitrile M',
      theirs: 'Nitrile glove med.',
      branch: 'Nagpur',
      ourPrice: 310,
      theirPrice: 365,
      same: null,
    ),
    (
      id: 't2',
      ours: 'Cannula 20G',
      theirs: 'IV cannula pink',
      branch: 'Nashik',
      ourPrice: 38,
      theirPrice: 44,
      same: null,
    ),
    (id: 't3', ours: 'Saline 500 ml', theirs: 'NS 500', branch: 'Nagpur', ourPrice: 24, theirPrice: 24, same: null),
    (id: 't4', ours: 'Gauze roll', theirs: 'Gauze bandage', branch: 'Nashik', ourPrice: 28, theirPrice: 30, same: true),
  ];
  @override
  List<Twin> empty() => const [];

  Future<void> say(String id, {required bool same}) => change(
    (all) => all.withOne(
      (t) => t.id == id,
      (t) => (
        id: t.id,
        ours: t.ours,
        theirs: t.theirs,
        branch: t.branch,
        ourPrice: t.ourPrice,
        theirPrice: t.theirPrice,
        same: same,
      ),
    ),
  );
}
