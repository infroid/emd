import 'dart:math' as math;

import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

const viewNames = {
  BodyLayer.skin: 'Skin',
  BodyLayer.muscles: 'Muscles',
  BodyLayer.bones: 'Bones',
  BodyLayer.organs: 'Organs',
  BodyLayer.vessels: 'Vessels',
  BodyLayer.nerves: 'Nerves',
  BodyLayer.lymph: 'Lymph',
};

/// One key for each view, with its picture. All seven stay in reach of a thumb, also on a small phone.
class ViewKeys extends StatelessWidget {
  const ViewKeys({required this.figure, required this.chosen, required this.onChosen, super.key});
  final BodyFigure figure;
  final BodyLayer chosen;
  final ValueChanged<BodyLayer> onChosen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Seven words need this much to stand apart. Where there is less, on a small phone or with very large letters, all seven shrink alike.
      final wide = math.max(box.maxWidth, MediaQuery.textScalerOf(context).scale(26) / 26 * 420);
      final each = wide / BodyLayer.values.length;
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: wide,
          child: Row(
            children: [
              for (final view in BodyLayer.values)
                SizedBox(
                  width: each,
                  child: _ViewKey(
                    view,
                    figure: figure,
                    on: view == chosen,
                    size: (each - 8).clamp(40, 60),
                    onPressed: () => onChosen(view),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _ViewKey extends StatelessWidget {
  const _ViewKey(this.view, {required this.figure, required this.on, required this.size, required this.onPressed});
  final BodyLayer view;
  final BodyFigure figure;
  final bool on;
  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onPressed: onPressed,
      role: PressRole.tab,
      on: on,
      label: viewNames[view],
      shape: const ReliefShape.round(24),
      builder: (context, down) => Column(
        children: [
          Relief(
            up: !down && !on,
            dent: down || on,
            quick: down,
            shape: const ReliefShape.pill(),
            fill: EmdFill.flat(on || down ? c.well : c.bg),
            edge: on ? BorderSide(color: c.action, width: 2) : context.keyEdge,
            child: SizedBox.square(
              dimension: size,
              child: ClipOval(
                child: Image.asset(
                  'assets/views/${figure.letter}_${view.name}.webp',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          const Gap.s(),
          Words.small(viewNames[view]!, tone: on ? Tone.plain : Tone.muted, strong: on, lines: 1),
        ],
      ),
    );
  }
}
