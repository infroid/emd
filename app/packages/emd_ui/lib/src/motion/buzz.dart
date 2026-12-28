import 'dart:async';

import 'package:flutter/services.dart';

/// A short buzz: something was done. It only adds to what is seen. Only a failure buzzes twice.
abstract final class Buzz {
  static void once() => unawaited(HapticFeedback.lightImpact());

  /// One line further on a wheel.
  static void tick() => unawaited(HapticFeedback.selectionClick());

  static void failed() {
    unawaited(HapticFeedback.heavyImpact());
    Timer(const Duration(milliseconds: 90), () => unawaited(HapticFeedback.heavyImpact()));
  }
}
