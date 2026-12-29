import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

extension Again on Ref {
  /// Loads this provider again after a while: for something that moves on without the person, such as a payment or an SOS. Call it
  /// inside the provider, only while there is something to wait for. It stops when nobody looks any more.
  void again(Duration after) {
    // the person may have left while the answer was on its way
    if (!mounted) return;
    final timer = Timer(after, invalidateSelf);
    onDispose(timer.cancel);
  }
}
