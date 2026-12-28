import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// For a part with a button that asks the server for something. While an answer is on its way [busy] is true and nothing is asked twice.
mixin Busy<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool busy = false;

  /// True when it was done. A failure is said in a toast, [refused] has words for the codes of this call.
  Future<bool> attempt(Future<void> Function() act, {String? Function(String code)? refused}) async {
    if (busy) return false;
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
