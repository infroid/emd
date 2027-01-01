import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../visits_model.dart';

extension VisitWords on BuildContext {
  /// "2.4 km".
  String kilometres(double km) => words.visitsKm(say.number(km, decimals: 1));

  /// How the wound looked, or what was measured outside the range, who was told and what they said.
  String? taskNote(HomeTask t) {
    final told = t.told;
    final all = [
      ?t.note,
      ?t.off,
      if (told != null) '${words.visitsTold(told.who)}, ${say.time(told.at)}: ${told.said}',
    ];
    return all.isEmpty ? null : all.join('. ');
  }
}
