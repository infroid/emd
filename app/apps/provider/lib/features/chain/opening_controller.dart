import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

enum StepKind { gst, agreement, licence, doctors, page, practice, stock, printer, tv }

/// Something that only a person can do before a branch opens.
@immutable
class OpenStep {
  const OpenStep(this.kind, {this.done = false, this.who = '', this.blocks = false, this.reminded = false});
  final StepKind kind;
  final bool done, reminded;
  final String who;

  /// No real patient before this is done.
  final bool blocks;
  OpenStep get remind => OpenStep(kind, done: done, who: who, blocks: blocks, reminded: true);
}

@immutable
class Opening {
  const Opening(this.name, this.days, this.copied, this.steps, {this.like = 'Nashik'});
  final String name;
  final int days;

  /// What the template of [like], another branch, did by itself.
  final int copied;
  final String like;
  final List<OpenStep> steps;
  int get done => copied + steps.where((s) => s.done).length;
  int get all => copied + steps.length;
}

final openingProvider = AsyncNotifierProvider<OpeningKeeper, List<Opening>>(OpeningKeeper.new);

class OpeningKeeper extends SampleDesk<List<Opening>> {
  @override
  List<Opening> filled() => const [
    Opening('Kolhapur', 10, 9, [
      OpenStep(StepKind.licence, who: 'Sana Khan', blocks: true),
      OpenStep(StepKind.doctors, who: 'EMD', blocks: true),
      OpenStep(StepKind.stock, who: 'Sana Khan'),
      OpenStep(StepKind.printer, who: 'Bhavesh More'),
      OpenStep(StepKind.practice, who: 'Bhavesh More', blocks: true),
      OpenStep(StepKind.gst, done: true, blocks: true),
      OpenStep(StepKind.agreement, done: true, blocks: true),
      OpenStep(StepKind.page, done: true),
      OpenStep(StepKind.tv, done: true),
    ]),
  ];
  @override
  List<Opening> empty() => const [];

  /// A new branch copies the prices, rules, lists and jobs of [like], and the first one of a group begins with none. What only a person
  /// can do is still open.
  Future<void> start(String name, {required String like, required int days, required String who}) => change(
    (all) => [
      ...all,
      Opening(name, days, like.isEmpty ? 0 : 9, [
        for (final k in StepKind.values)
          OpenStep(k, who: k == StepKind.doctors ? 'EMD' : who, blocks: k.index < 4 || k == StepKind.practice),
      ], like: like),
    ],
  );

  Future<void> remind(String name) => change(
    (all) => all.withOne(
      (o) => o.name == name,
      (o) => Opening(o.name, o.days, o.copied, [for (final s in o.steps) s.done ? s : s.remind], like: o.like),
    ),
  );

  /// A person says that it is done.
  Future<void> tick(String name, StepKind kind) => change(
    (all) => all.withOne(
      (o) => o.name == name,
      (o) => Opening(o.name, o.days, o.copied, [
        for (final s in o.steps) s.kind == kind ? OpenStep(kind, done: true, who: s.who, blocks: s.blocks) : s,
      ], like: o.like),
    ),
  );
}

/// Somebody goes from one branch to another. Head office sees the way and the clock, not the person.
typedef Move = ({String no, String from, String to, Obj obj, String needs, int left, int at});

final movesProvider = AsyncNotifierProvider<MovesKeeper, List<Move>>(MovesKeeper.new);

class MovesKeeper extends SampleDesk<List<Move>> {
  @override
  List<Move> filled() => const [
    (no: 'M 214', from: 'Nashik', to: 'Pune', obj: Obj.ambulance, needs: 'icu', left: 95, at: 2),
    (no: 'M 215', from: 'Nagpur', to: 'Pune', obj: Obj.surgeon, needs: 'theatre', left: 210, at: 0),
    (no: 'M 213', from: 'Pune', to: 'Nashik', obj: Obj.home, needs: 'near', left: 0, at: 4),
  ];
  @override
  List<Move> empty() => const [];

  /// The receiving branch keeps a bed, and says so.
  Future<void> next(String no) => change(
    (all) => all.withOne(
      (m) => m.no == no,
      (m) => (no: m.no, from: m.from, to: m.to, obj: m.obj, needs: m.needs, left: m.left, at: m.at + 1),
    ),
  );
}
