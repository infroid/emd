import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/measures.dart';

/// What the advice asks to write down. Null when it asks for nothing, or for something that is not one number.
Measure? measureToLog(MyVisit visit) {
  final key = visit.advice?.measure, measure = key == null ? null : measureBehind(key);
  return measure?.shape == Shape.number ? measure : null;
}

/// The advice of the doctor. A translation comes from a machine, so the doctor's own words stay with it.
class AdviceNote extends StatelessWidget {
  const AdviceNote(this.advice, {super.key});
  final TranslatedText advice;

  @override
  Widget build(BuildContext context) {
    final w = context.words, translated = advice.translation;
    final own = translated == null || advice.translationLanguage != context.say.locale;
    return EmdNote(
      own ? advice.original : [translated, w.linkPagesTranslated(advice.original)].join('\n'),
      title: w.linkPagesAdvice,
    );
  }
}
