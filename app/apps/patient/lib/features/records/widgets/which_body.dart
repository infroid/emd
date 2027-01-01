import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Asked once, when nobody has said whose body to show.
class WhichBody extends ConsumerWidget {
  const WhichBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return Column(
      spacing: 16,
      children: [
        Words.head(w.recordsWhichBody),
        Expanded(
          child: BodyChoice(
            names: {BodyFigure.one: w.recordsWoman, BodyFigure.two: w.recordsMan},
            onChosen: (figure) => ref.read(phoneSettingsProvider.notifier).setFigure(figure.letter),
          ),
        ),
      ],
    );
  }
}
