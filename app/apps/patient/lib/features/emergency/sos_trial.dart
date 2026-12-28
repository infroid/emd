import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sos_controller.dart';

/// Only in the mock: what the pretend service does with the next SOS.
enum TrialAnswer { waiting, answered, notSent, offline }

@immutable
class SosTrial {
  const SosTrial(this.answer, {this.crew = false});
  final TrialAnswer answer;

  /// The answer names a crew.
  final bool crew;
}

/// No answer at first: nobody who only tries the app should see a service that answers.
final sosTrialProvider = NotifierProvider<SosTrialKeeper, SosTrial>(SosTrialKeeper.new);

class SosTrialKeeper extends Notifier<SosTrial> {
  @override
  SosTrial build() => const SosTrial(TrialAnswer.waiting);

  MockSwitches get _switches => ref.read(mockServerProvider).switches;

  /// What the next one gets.
  void next(TrialAnswer answer, {bool crew = false}) => state = SosTrial(answer, crew: crew);

  /// Tells the pretend server, just before something is sent.
  void play() => _switches.sos = switch (state) {
    SosTrial(answer: TrialAnswer.answered, crew: true) => 'crew',
    SosTrial(:final answer) => answer.name,
  };

  /// The rest of the app is not without a connection because of this trial.
  void rest() {
    if (state.answer != TrialAnswer.offline) return;
    _switches.offline = false;
    state = build();
  }

  /// Chooses, and shows it at once with a new SOS.
  Future<void> pick(TrialAnswer answer, {bool? crew}) async {
    final keeper = ref.read(sosProvider.notifier), now = ref.read(sosNowProvider);
    if (now == null || now.run.busy) return;
    final named = crew ?? state.crew, again = now.phase.failed;
    if (!again) await keeper.cancel();
    next(answer, crew: named);
    _switches.offline = answer == TrialAnswer.offline;
    await (again ? keeper.tryAgain() : keeper.start());
  }
}
