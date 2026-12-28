import 'dart:math';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';

/// The person's own goal. Closes with what was done. It starts from the goal they have, else from their last value, never from one that we made up.
///
/// For a clinician to confirm: from which goal on, such as a very low weight, the app has to say something.
class GoalSheet extends ConsumerStatefulWidget {
  const GoalSheet(this.now, {super.key});
  final MeasureNow now;

  @override
  ConsumerState<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<GoalSheet> {
  Measure get _m => widget.now.measure;
  Target? get _old => widget.now.target;

  num get _step => switch (_m.id) {
    'steps' => 500,
    'activeMinutes' || 'protein' => 5,
    'sleep' => 15,
    'weight' => .5,
    _ => 1,
  };

  /// A goal of nothing is no goal.
  late final num _least = max(_m.canBe?.$1 ?? 0, _step);
  late num _goal = _old?.goal ?? max((widget.now.last!.value / _step).round() * _step, _least);
  late DateTime? _by = _old?.goalBy;

  void _save() {
    ref.read(targetsProvider.notifier).set(_m.id, Target(goal: _goal, goalBy: _by));
    context.closeSheet(context.words.trackGoalSet);
  }

  void _remove() {
    ref.read(targetsProvider.notifier).remove(_m.id);
    context.closeSheet(context.words.trackGoalRemoved);
  }

  Future<void> _pickDay(Day today) async {
    final day = await context.askDay(
      context.words.trackGoalBy,
      start: _by?.indiaDay ?? today.add(90),
      first: today.add(1),
      last: today.add(3 * 365),
    );
    if (mounted && day != null) setState(() => _by = day.at(720));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, name = context.nameOf(_m), by = _by, unit = context.unitOf(_m);
    final amount = _m.shape == Shape.span
        ? context.amountOf(_m, _goal)
        : context.say.number(_goal, decimals: _m.decimals);
    return EmdSheet(
      title: w.trackYourGoal,
      sub: name,
      foot: [
        EmdButton(w.logSave, onPressed: _save),
        if (_old?.goal != null) EmdButton.quiet(w.trackRemoveGoal, red: true, onPressed: _remove),
      ],
      children: [
        Center(
          child: EmdStepper(
            value: _goal,
            step: _step,
            min: _least,
            max: _m.canBe?.$2 ?? double.infinity,
            less: w.trackLess(name),
            more: w.trackMore(name),
            words: _m.shape == Shape.span ? amount : '$amount $unit'.trim(),
            onChanged: (goal) => setState(() => _goal = goal),
          ),
        ),
        if (_m.id == 'weight') ...[
          const Gap(),
          EmdPicker(
            w.trackGoalBy,
            value: by == null ? null : context.say.date(by.indiaDay, year: true),
            hint: w.trackNoDay,
            icon: EmdIcons.calendar,
            onPressed: () => _pickDay(widget.now.now.indiaDay),
          ),
        ],
      ],
    );
  }
}
