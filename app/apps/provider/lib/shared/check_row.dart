import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'chart.dart';
import 'patient_words.dart';

extension CheckWords on BuildContext {
  /// "Pain 3 of 10, needs help to walk, sore skin: left heel".
  String checkSaid(Assessment a) {
    final all = [
      a.pain == 0 ? words.checkNoPain : words.checkPain(a.pain),
      for (final q in fallQuestions)
        if (a.falls.contains(q)) words.checkFall(q),
      if (a.sore.isNotEmpty) words.checkSore(a.sore),
    ];
    return [for (final (i, t) in all.indexed) i == 0 ? t : t[0].toLowerCase() + t.substring(1)].join(', ');
  }
}

/// What the last check of a shift has found, who did it and when.
class CheckRow extends StatelessWidget {
  const CheckRow(this.check, {super.key, this.onPressed});

  /// Null: nobody has checked yet.
  final Assessment? check;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = check;
    return EmdRow(
      context.words.checkShift,
      obj: Obj.clipboard,
      sub: c == null
          ? null
          : '${context.checkSaid(c)}${onPressed == null ? '\n${shortName(c.by)}, ${context.say.dayTime(c.at)}' : ''}',
      when: c == null || onPressed == null ? null : context.say.dayTime(c.at),
      subTone: c != null && (c.falls.isNotEmpty || c.sore.isNotEmpty) ? Tone.warn : Tone.muted,
      onPressed: onPressed,
    );
  }
}
