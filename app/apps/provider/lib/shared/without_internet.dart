import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'sample_desk.dart';

/// What was written down without internet and still has to go to the server, in the order in which it happened. It goes as soon as the
/// server answers again. `app/OPEN.md` says what the server has to do for it.
final notSentProvider = NotifierProvider<NotSent, List<String>>(NotSent.new);

class NotSent extends Notifier<List<String>> {
  @override
  List<String> build() {
    ref.listen(connectionProvider.select((c) => c.offline), (_, offline) {
      if (!offline) state = const [];
    });
    return const [];
  }

  void add(String what) => state = [...state, what];
}

/// The lists on the device that hold something from a time without internet. They go when the person signs out.
final _copiesProvider = Provider((ref) {
  ref.watch(sessionProvider);
  return <Object, Object?>{};
});

/// A list of today that the desk cannot do without. It is kept on the device, and [write] goes on without internet. Everything that
/// somebody else has to know or agree to at once still asks the server with [change]: a booking, a UPI payment, an alarm.
mixin OnDevice<T> on SampleDesk<T> {
  /// Which of several lists of this kind: the money of this clinic or of that one.
  Object? get copyOf => null;
  Object get _key => (runtimeType, copyOf);
  Map<Object, Object?> get _copies => ref.read(_copiesProvider);

  @override
  Future<T> build() async {
    final copies = _copies, key = _key;
    try {
      final fresh = await super.build();
      return copies.containsKey(key) ? copies[key] as T : fresh;
    } on Offline {
      if (copies.containsKey(key)) return copies[key] as T;
      final s = ref.read(mockServerProvider).switches;
      if (!s.usedBefore) rethrow;
      return s.empty ? empty() : filled();
    }
  }

  @override
  Future<void> change(T Function(T now) next) async {
    await super.change(next);
    if (_copies.containsKey(_key)) _copies[_key] = state.requireValue;
  }

  /// Like [change], and without internet it is done on the device. [waits] stands on the list of what is to be sent. Left out for a step
  /// that belongs to another one.
  Future<void> write(T Function(T now) next, {String? waits}) async {
    try {
      await change(next);
    } on Offline {
      if (waits != null) ref.read(notSentProvider.notifier).add(waits);
      state = AsyncData(next(state.requireValue));
      _copies[_key] = state.requireValue;
    }
  }
}

/// How much waits for the internet, on top of a page. It says once when all of it is gone.
class NotSentLine extends ConsumerWidget {
  const NotSentLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, n = ref.watch(notSentProvider).length;
    ref.listen(notSentProvider, (before, now) {
      if (now.isEmpty && (before?.isNotEmpty ?? false) && (ModalRoute.of(context)?.isCurrent ?? true)) {
        context.toast(w.sentAll);
      }
    });
    return n == 0 ? const SizedBox() : EmdStateLine(w.notSent(n), icon: EmdIcons.cloudArrowUp, tone: Tone.warn);
  }
}
