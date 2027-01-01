import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import 'body_part.dart';

/// The two people side by side, for who has not said whose body stands there.
class BodyChoice extends StatelessWidget {
  const BodyChoice({super.key, required this.names, required this.onChosen});

  /// What a figure is called, under it and for a screen reader.
  final Map<BodyFigure, String> names;
  final ValueChanged<BodyFigure> onChosen;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 16,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final MapEntry(key: figure, value: name) in names.entries)
        Expanded(
          child: SoftPress(
            onPressed: () => onChosen(figure),
            label: name,
            shape: const ReliefShape.round(32),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
              child: Column(
                spacing: 8,
                children: [
                  Expanded(
                    child: Image.asset(
                      'assets/stills/${figure.letter}_${BodyLayer.skin.name}.webp',
                      package: 'emd_body3d',
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                  ExcludeSemantics(child: Words(name, strong: true, center: true)),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
