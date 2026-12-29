import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter/foundation.dart';

/// The five movements to feel, in the order in which a person meets them.
enum TrialStep {
  turn('Turn', 'Drag until you see its back.'),
  inside('Look inside', 'Press Inside.'),
  heart('Heart comes out', 'Turn it to the front, then tap the heart.'),
  back('Back', 'Press the arrow at the top left.'),
  lungs('Lungs', 'Tap the lungs, then turn them.');

  const TrialStep(this.words, this.ask);
  final String words, ask;
}

enum Feel {
  right('Right'),
  tooFast('Too fast'),
  confusing('Confusing'),
  stuck('Could not do it');

  const Feel(this.words);
  final String words;
}

/// Leads through the movements. A movement counts as done when the body has arrived, not when a key was pressed.
class Trial extends ChangeNotifier {
  Trial(this.motion) {
    motion.addListener(look);
  }

  /// How long to play.
  static const whole = Duration(minutes: 3);

  final BodyMotion motion;
  final feels = <TrialStep, Feel>{};
  TrialStep? _step = TrialStep.values.first;
  bool _done = false, _over = false;
  bool _seenBack = false, _turnedPart = false;
  Duration played = Duration.zero;

  /// Null once all five are felt: then one plays as one likes.
  TrialStep? get step => _step;

  /// The movement was made, now the question how it felt.
  bool get done => _done;

  /// The person asked for the result.
  bool get over => _over;
  Duration get left => played >= whole ? Duration.zero : whole - played;

  /// Looks whether the movement that was asked for has been made. Called for every picture.
  void look() {
    final step = _step;
    if (step == null || _done) return;
    final m = motion;
    final made = switch (step) {
      TrialStep.turn => _seenBack && !m.travelling,
      TrialStep.inside => m.isOpen && m.open.value > .98,
      TrialStep.heart => m.shown == BodyPart.heart && m.out[BodyPart.heart]!.value > .97,
      TrialStep.back => m.shown == null && m.out[BodyPart.heart]!.value < .02,
      TrialStep.lungs => m.shown == BodyPart.lungs && _turnedPart && !m.travelling,
    };
    if (!made) return;
    _done = true;
    notifyListeners();
  }

  /// The finger let go of the body, or of the part that is out.
  void turned() {
    if (motion.shown != null) _turnedPart = true;
    if (motion.facesAway) _seenBack = true;
    look();
  }

  void feel(Feel feel) {
    final step = _step;
    if (step == null) return;
    feels[step] = feel;
    _done = false;
    _turnedPart = false;
    var next = step.index + 1;
    // Who could not take the heart out has nothing to put back.
    if (step == TrialStep.heart && feel == Feel.stuck && motion.shown == null) feels[TrialStep.values[next++]] = feel;
    _step = next < TrialStep.values.length ? TrialStep.values[next] : null;
    notifyListeners();
    look();
  }

  void tick(Duration more) {
    if (_over) return;
    played += more;
    notifyListeners();
  }

  void finish() {
    _over = true;
    notifyListeners();
  }

  @override
  void dispose() {
    motion.removeListener(look);
    super.dispose();
  }
}
