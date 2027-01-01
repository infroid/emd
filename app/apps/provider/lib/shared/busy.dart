import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'log.dart';
import 'money_book.dart';
import 'role.dart';

/// For a part with a button that asks the server for something. While an answer is on its way [busy] is true and nothing is asked twice.
mixin Busy<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool busy = false;

  /// True when it was done. A failure is said in a toast, [refused] has words for the codes of this call. [log]: the line that stays in the
  /// log of the place when it was done.
  Future<bool> attempt(
    Future<void> Function() act, {
    String? Function(String code)? refused,
    (LogKind kind, String what)? log,
  }) async {
    if (busy || !mounted) return false;
    setState(() => busy = true);
    final write = log == null ? null : _pen(log);
    try {
      await act();
      write?.call();
      return true;
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e, refused: refused);
      return false;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Everything it needs is taken before the act: the page can be gone when the answer comes.
  VoidCallback _pen((LogKind kind, String what) log) {
    final role = RoleScope.of(context), where = context.words.logWhere(context.wide ? 'computer' : 'phone');
    final book = ref.read(loggedProvider(role.firm).notifier), clock = ref.read(clockProvider);
    return () => book.add(LogLine(clock.now(), seatOf(role).person, log.$1, log.$2, where: where));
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
