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
  const Opening(this.name, this.days, this.copied, this.steps);
  final String name;
  final int days;

  /// What the template of another branch did by itself.
  final int copied;
  final List<OpenStep> steps;
  int get done => copied + steps.where((s) => s.done).length;
  int get all => copied + steps.length;
}

final openingProvider = AsyncNotifierProvider<OpeningKeeper, Opening?>(OpeningKeeper.new);

class OpeningKeeper extends SampleDesk<Opening?> {
  @override
  Opening? filled() => const Opening('Kolhapur', 10, 9, [
    OpenStep(StepKind.licence, who: 'Sana Khan', blocks: true),
    OpenStep(StepKind.doctors, who: 'EMD', blocks: true),
    OpenStep(StepKind.stock, who: 'Sana Khan'),
    OpenStep(StepKind.printer, who: 'Bhavesh More'),
    OpenStep(StepKind.practice, who: 'Bhavesh More', blocks: true),
    OpenStep(StepKind.gst, done: true, blocks: true),
    OpenStep(StepKind.agreement, done: true, blocks: true),
    OpenStep(StepKind.page, done: true),
    OpenStep(StepKind.tv, done: true),
  ]);
  @override
  Opening? empty() => null;

  Future<void> remind() => change(
    (o) => o == null ? null : Opening(o.name, o.days, o.copied, [for (final s in o.steps) s.done ? s : s.remind]),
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
