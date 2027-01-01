import 'dart:math' as math;

import 'package:emd_body3d/emd_body3d.dart' hide BodyPart;
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/body_health.dart';
import '../../../shared/body_places.dart';
import '../../../shared/which_body.dart';

/// The own body in 3D in the middle of Home, and beside it what belongs to it: the readings to the left, the ways on to the right. A finger
/// turns it. A touch opens the Body map, with the part that was touched already out. An amber dot stands on what to ask a doctor about.
class HomeBody extends ConsumerStatefulWidget {
  const HomeBody({super.key, this.left = const [], this.right = const []});

  /// Two on each side at most, so that the body stays free.
  final List<RingItem> left, right;

  /// Whether there is room beside the body. Not with large letters or on a small phone.
  static bool hasRoom(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(10) < 13;

  @override
  ConsumerState<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends ConsumerState<HomeBody> {
  late final BodyMotion _motion;

  @override
  void initState() {
    super.initState();
    final pulse = ref.read(measureProvider('hr')).last;
    _motion = BodyMotion(
      pulse: pulse == null ? const Pulse.none() : Pulse(pulse.value.toDouble()),
      first: BodyLayer.organs,
    );
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _open(BodyPartId? id) => id == null ? context.open('anatomy') : context.open('organ', {'id': id.value});

  @override
  Widget build(BuildContext context) {
    final alone = widget.left.isEmpty && widget.right.isEmpty;
    final screen = MediaQuery.sizeOf(context), figure = ref.watch(figureProvider), asks = ref.watch(asksFigureProvider);
    return Center(
      child: SizedBox(
        width: 480,
        height: math.max(alone ? 240 : 300, math.min(screen.width * .8, screen.height * .38)).roundToDouble(),
        child: asks
            ? const WhichBody()
            : Stack(
                fit: StackFit.expand,
                children: [
                  if (figure != null) _stage(context, figure),
                  if (widget.left.isNotEmpty) _side(widget.left, left: 0),
                  if (widget.right.isNotEmpty) _side(widget.right, right: 0),
                ],
              ),
      ),
    );
  }

  Widget _side(List<RingItem> items, {double? left, double? right}) => Positioned(
    left: left,
    right: right,
    top: 0,
    bottom: 0,
    width: 92,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(width: 92, child: EmdRings(items, columns: 1, size: 72)),
    ),
  );

  Widget _stage(BuildContext context, BodyFigure figure) {
    final parts = ref.watch(bodyPartsProvider).value ?? const <BodyPart>[];
    return BodyStage(
      motion: _motion,
      figure: figure,
      margin: context.side,
      label: context.words.homeBodyMap,
      marks: [
        for (final part in parts.watched)
          if (bodyPlaces[part.id] case final place? when place.layer == _motion.layer)
            BodyMark(
              place,
              say: context.words.homeAskAbout(context.words.bodyPart(part.id.name)),
              watch: true,
              at: dotOn(part.id),
              onPressed: () => _open(part.id),
            ),
      ],
      onTouch: (touch) => _open(touch == null ? null : healthOf(touch.part.net, touch.part.name)),
    );
  }
}
