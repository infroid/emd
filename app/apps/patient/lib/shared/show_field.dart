import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

extension ShowField on GlobalKey {
  /// Brings a field into view after a try to save, so that what is wrong with it can be read.
  void show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = currentContext;
    if (context == null) return;
    final time = context.still ? Duration.zero : EmdMotion.move;
    Scrollable.ensureVisible(context, alignment: .3, duration: time, curve: EmdMotion.settle);
  });
}
