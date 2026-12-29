import 'dart:async';

import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'frame_meter.dart';
import 'measured.dart';
import 'phone.dart';
import 'result.dart';
import 'result_page.dart';
import 'steps.dart';
import 'trial_card.dart';

/// The body fills the page, the card at the foot leads through the movements.
class TrialPage extends StatefulWidget {
  const TrialPage({super.key});

  @override
  State<TrialPage> createState() => _TrialPageState();
}

class _TrialPageState extends State<TrialPage> with SingleTickerProviderStateMixin {
  // A made-up pulse: the heart has to beat to be judged.
  final _motion = BodyMotion(pulse: const Pulse(72, when: 'today, 7:10 AM'));
  final _health = BodyHealth();
  late final _trial = Trial(_motion);
  late final _meter = FrameMeter(() => _motion.travelling, health: _health)..section = _sectionOf(TrialStep.turn);
  Timer? _clock;
  BodyFigure _figure = BodyFigure.one;
  double _card = 200;
  Duration? _first;
  Object? _failed;
  int? _heatBefore;
  TrialResult? _result;

  static String _sectionOf(TrialStep? step) => step?.words ?? 'Free play';

  @override
  void initState() {
    super.initState();
    _trial.addListener(_changed);
    _motion.addListener(_changed);
    _meter.start();
    unawaited(Phone.ask().then((p) => _heatBefore = p.heat));
  }

  @override
  void dispose() {
    _clock?.cancel();
    _meter.stop();
    _trial.dispose();
    _motion.dispose();
    super.dispose();
  }

  /// Can be called while a picture is being made, so the page is built again with the next one.
  void _changed() {
    _meter.section = _sectionOf(_trial.step);
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      setState(() {});
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => mounted ? setState(() {}) : null);
      SchedulerBinding.instance.scheduleFrame();
    }
  }

  /// The three minutes begin with the first picture.
  void _ready(Duration after) {
    _first ??= after;
    _clock ??= Timer.periodic(const Duration(seconds: 1), (_) => _trial.tick(const Duration(seconds: 1)));
  }

  Future<void> _finish() async {
    _clock?.cancel();
    final rate = View.of(context).display.refreshRate, phone = await Phone.ask();
    // The last pictures are told about a second late.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    _trial.finish();
    setState(
      () => _result = TrialResult(
        shots: [..._meter.shots],
        first: _first,
        feels: {..._trial.feels},
        phone: phone,
        played: _trial.played,
        rate: rate,
        heatBefore: _heatBefore,
        failed: _failed,
        softest: _meter.softest,
        heldBack: _health.heldBack,
      ),
    );
  }

  void _part(BodyPart? part) {
    if (part == null) {
      if (_motion.shown != null) _motion.back();
      return;
    }
    if (part != _motion.shown) unawaited(HapticFeedback.selectionClick());
    _motion.show(part);
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    if (result != null) return ResultPage(result);
    final m = _motion, shown = m.shown, top = MediaQuery.viewPaddingOf(context).top + 72;
    return PopScope(
      canPop: shown == null && !m.isOpen,
      onPopInvokedWithResult: (gone, _) => gone ? null : m.back(),
      child: ColoredBox(
        color: context.c.bg,
        child: Stack(
          children: [
            Positioned.fill(
              child: Semantics(
                label: 'The body in 3D',
                child: BodyView(
                  motion: m,
                  health: _health,
                  figure: _figure,
                  top: top,
                  covered: _card,
                  onPart: _part,
                  onTurned: _trial.turned,
                  onReady: _ready,
                  onFailed: (e) => setState(() => _failed = e),
                  fallback: const _No3D(),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.viewPaddingOf(context).top,
              left: 0,
              right: 0,
              child: EmdHead(
                shown == null ? 'Your body' : partNames[shown]!,
                leading: shown == null
                    ? null
                    : EmdKey(EmdIcons.chevronLeft, label: 'Back to the body', onPressed: m.back),
                trailing: [
                  if (shown == null)
                    EmdKey(
                      EmdIcons.people,
                      label: 'The other figure',
                      onPressed: () =>
                          setState(() => _figure = _figure == BodyFigure.one ? BodyFigure.two : BodyFigure.one),
                    ),
                ],
              ),
            ),
            Positioned(left: 0, right: 0, bottom: 0, height: _card + 24, child: const _Fade()),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Measured(
                onSize: (size) => setState(() => _card = size.height),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(context.side, 12, context.side, 12 + context.safeBottom),
                  child: TrialCard(trial: _trial, failed: _failed != null, onResult: () => unawaited(_finish())),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const partNames = {
  BodyPart.heart: 'Heart',
  BodyPart.lungs: 'Lungs',
  BodyPart.brain: 'Brain',
  BodyPart.larynx: 'Voice box',
  BodyPart.liver: 'Liver',
  BodyPart.stomach: 'Stomach',
  BodyPart.kidneys: 'Kidneys and bladder',
  BodyPart.digestion: 'Bowel',
};

/// The body goes softly under the card, it is not cut off.
class _Fade extends StatelessWidget {
  const _Fade();

  @override
  Widget build(BuildContext context) {
    final bg = context.c.bg;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bg.withValues(alpha: 0), bg.withValues(alpha: .92), bg],
            stops: const [0, .3, .45],
          ),
        ),
      ),
    );
  }
}

class _No3D extends StatelessWidget {
  const _No3D();

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Words('This phone could not draw the body in 3D. Please send the result, it says why.', center: true),
    ),
  );
}
