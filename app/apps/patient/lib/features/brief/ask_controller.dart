import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the brief asks while the person did not choose. These are our own questions with one tap for an answer, never a medical
/// questionnaire. For a clinician to confirm.
const _usual = ['sleepSaid', 'energy', 'mood'];

/// At most three questions: those the person chose for the brief. Whoever switched all of them off is asked nothing.
final questionsProvider = Provider.autoDispose<List<Measure>>((ref) {
  final plan = ref.watch(trackPlanProvider).where((t) => t.inBrief);
  final ids = plan.isEmpty ? _usual : plan.where((t) => t.on).map((t) => t.measure);
  return ids.map(measureOf).where((m) => m.shape == Shape.choice).take(3).toList();
});

/// What the person answered today, by the id of the measure.
final answersProvider = Provider.autoDispose<Map<String, Reading>>((ref) {
  final today = ref.watch(nowProvider).indiaDay, asked = {for (final m in ref.watch(questionsProvider)) m.id};
  return {
    for (final r in ref.watch(readingsProvider))
      if (asked.contains(r.measure) && r.source == Source.person && r.at.indiaDay == today) r.measure: r,
  };
});

/// One question at a time. Nothing is kept before the last one was answered or skipped.
class Asking {
  const Asking(this.questions, {this.at = 0, this.picked = const {}});
  final List<Measure> questions;
  final int at;

  /// The answers of this round. A question that was skipped is not in it, so it never counts as fine.
  final Map<String, int> picked;

  Measure get now => questions[at];
  bool get last => at == questions.length - 1;
  Asking go(int to) => Asking(questions, at: to, picked: picked);
}

final askingProvider = NotifierProvider.autoDispose<AskingKeeper, Asking>(AskingKeeper.new);

class AskingKeeper extends Notifier<Asking> {
  @override
  Asking build() => Asking(ref.read(questionsProvider));

  void pick(int answer) =>
      state = Asking(state.questions, at: state.at, picked: {...state.picked, state.now.id: answer});

  /// Leaves the question as it was before this round.
  void skip() => state = Asking(state.questions, at: state.at, picked: {...state.picked}..remove(state.now.id));

  /// False after the last question.
  bool next() {
    if (state.last) return false;
    state = state.go(state.at + 1);
    return true;
  }

  void back() => state = state.go(state.at - 1);

  /// Keeps the answers of this round on the phone. One that was changed takes the place of today's. False: there is no answer to keep.
  bool save() {
    final before = ref.read(answersProvider), readings = ref.read(readingsProvider.notifier);
    for (final m in state.questions) {
      final answer = state.picked[m.id], old = before[m.id];
      if (answer != null && answer != old?.value) readings.add(m, answer, insteadOf: old);
    }
    return state.picked.isNotEmpty || before.isNotEmpty;
  }
}
