import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// For a part with a button that asks the server for something. While an answer is on its way [busy] is true and nothing is asked twice.
mixin Busy<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool busy = false;

  /// True when it was done. A failure is said in a toast, [refused] has words for the codes of this call.
  Future<bool> attempt(Future<void> Function() act, {String? Function(String code)? refused}) async {
    if (busy || !mounted) return false;
    setState(() => busy = true);
    try {
      await act();
      return true;
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e, refused: refused);
      return false;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

/// For a button that comes to the place of another one: the second tap of a double tap must not reach it.
mixin Settling<T extends StatefulWidget> on State<T> {
  Timer? _timer;
  bool get settling => _timer?.isActive ?? false;

  void settle() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 900), () {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
