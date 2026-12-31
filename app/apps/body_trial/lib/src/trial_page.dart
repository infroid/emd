import 'dart:async';

import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'find_page.dart';
import 'frame_meter.dart';
import 'measured.dart';
import 'phone.dart';
import 'result.dart';
import 'result_page.dart';
import 'view_keys.dart';

/// The body fills the page. At the foot stand the seven views, at the top the name of what is out.
class TrialPage extends StatefulWidget {
  const TrialPage({super.key});

  @override
  State<TrialPage> createState() => _TrialPageState();
}

class _TrialPageState extends State<TrialPage> {
  // A made-up pulse: the heart has to beat to be judged.
  final _motion = BodyMotion(pulse: const Pulse(72, when: 'today, 7:10 AM'));
  final _health = BodyHealth();
  final _played = Stopwatch();
  late final _meter = FrameMeter(() => _motion.travelling, health: _health)..section = viewNames[BodyLayer.skin]!;
  BodyFigure _figure = BodyFigure.one;
  double _foot = 120;
  Duration? _first;
  Object? _failed;
  int? _heatBefore;

  @override
  void initState() {
    super.initState();
    _motion.addListener(_changed);
    _meter.start();
    unawaited(Phone.ask().then((p) => _heatBefore = p.heat));
  }

  @override
  void dispose() {
    _meter.stop();
    _motion.dispose();
    super.dispose();
  }

  /// Can be called while a picture is being made, so the page is built again with the next one.
  void _changed() {
    _meter.section = viewNames[_motion.layer]!;
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      setState(() {});
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => mounted ? setState(() {}) : null);
      SchedulerBinding.instance.scheduleFrame();
    }
  }

  void _ready(Duration after) {
    _first ??= after;
    _played.start();
  }

  Future<T?> _open<T>(Widget page) => Navigator.of(context).push<T>(
    PageRouteBuilder(
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ),
  );

  Future<void> _find() async {
    final found = await _open<Found>(FindPage(motion: _motion));
    if (found == null || !mounted) return;
    _motion
      ..see(found.$1)
      ..show(found.$2);
  }

  Future<void> _measured() async {
    final rate = View.of(context).display.refreshRate, phone = await Phone.ask();
    if (!mounted) return;
    unawaited(
      _open<void>(
        ResultPage(
          TrialResult(
            shots: [..._meter.shots],
            first: _first,
            phone: phone,
            played: _played.elapsed,
            rate: rate,
            heatBefore: _heatBefore,
            failed: _failed,
            softest: _meter.softest,
            heldBack: _health.heldBack,
          ),
        ),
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
    final m = _motion, shown = m.shown, away = shown != null || m.isNear;
    return PopScope(
      canPop: !away && m.layer == BodyLayer.skin,
      onPopInvokedWithResult: (gone, _) => gone ? null : m.back(),
      child: ColoredBox(
        color: context.c.bg,
        child: Stack(
          children: [
            Positioned.fill(
              child: Semantics(
                label: 'The body in 3D, ${viewNames[m.layer]!.toLowerCase()}',
                child: BodyView(
                  motion: m,
                  health: _health,
                  figure: _figure,
                  top: MediaQuery.viewPaddingOf(context).top + 72,
                  covered: _foot,
                  onPart: _part,
                  onReady: _ready,
                  onFailed: (e) => setState(() => _failed = e),
                  fallback: const _No3D(),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: MediaQuery.viewPaddingOf(context).top + 88,
              child: const _Fade(down: false),
            ),
            Positioned(
              top: MediaQuery.viewPaddingOf(context).top,
              left: 0,
              right: 0,
              child: Semantics(
                liveRegion: true,
                child: EmdHead(
                  shown?.name ?? 'Your body',
                  sub: _latin(shown),
                  leading: away
                      ? EmdKey(EmdIcons.chevronLeft, label: 'Back to the body', onPressed: m.back)
                      : EmdKey(EmdIcons.search, label: 'Find a part', onPressed: () => unawaited(_find())),
                  trailing: [
                    if (!away) ...[
                      EmdKey(EmdIcons.people, label: 'The other figure', onPressed: _other),
                      EmdKey(EmdIcons.activity, label: 'How this phone copes', onPressed: () => unawaited(_measured())),
                    ],
                  ],
                ),
              ),
            ),
            Positioned(left: 0, right: 0, bottom: 0, height: _foot + 24, child: const _Fade()),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Measured(
                onSize: (size) => setState(() => _foot = size.height),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + context.safeBottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_values[shown?.name] case final values?)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                          child: EmdSlab.pad(
                            children: [
                              EmdFacts(values),
                              const Gap.s(),
                              const Words.small('Made-up values', center: true),
                            ],
                          ),
                        ),
                      ViewKeys(figure: _figure, chosen: m.layer, onChosen: m.see),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _other() => setState(() => _figure = _figure == BodyFigure.one ? BodyFigure.two : BodyFigure.one);

  /// The medical name and the side, as far as the title does not say them.
  static String? _latin(BodyPart? part) {
    if (part == null) return null;
    final words = [if (part.medical != part.name) part.medical, if (part.side.isNotEmpty) part.side.toLowerCase()];
    return words.isEmpty ? null : words.join(', ');
  }
}

const _values = {
  'Heart': [('72', 'Pulse, today 7:10 AM'), ('118/76', 'Blood pressure'), ('172', 'Triglycerides')],
  'Lungs': [('98%', 'Oxygen'), ('16', 'Breaths a minute')],
};

/// The body goes softly under the keys and under the title, it is not cut off.
class _Fade extends StatelessWidget {
  const _Fade({this.down = true});
  final bool down;

  @override
  Widget build(BuildContext context) {
    final bg = context.c.bg;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: down ? Alignment.topCenter : Alignment.bottomCenter,
            end: down ? Alignment.bottomCenter : Alignment.topCenter,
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
