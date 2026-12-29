import 'package:emd_core/emd_core.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Where a value comes from, by name and by sight.
extension SourceWords on BuildContext {
  String sourceOf(Source source) => words.trackSource(source.name);
}

Obj sourceObj(Source source) => switch (source) {
  Source.watch => Obj.watch,
  Source.phone => Obj.mobile,
  Source.meter => Obj.glucose,
  Source.scale => Obj.scale,
  Source.cuff => Obj.cuff,
  Source.lab => Obj.report,
  Source.clinic => Obj.stethoscope,
  Source.person => Obj.user,
};
