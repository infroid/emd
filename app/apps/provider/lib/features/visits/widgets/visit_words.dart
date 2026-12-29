import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

extension VisitWords on BuildContext {
  /// "2.4 km".
  String kilometres(double km) => words.visitsKm(say.number(km, decimals: 1));
}
