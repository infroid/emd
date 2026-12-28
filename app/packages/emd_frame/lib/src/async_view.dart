import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'frame_words.dart';

/// Shows something that has to be loaded: the shape of what is coming, the thing itself, or what went wrong and a way on. Data that is
/// already there stays while it is loaded again, with one line above it if that did not work.
class AsyncView<T> extends StatelessWidget {
  const AsyncView(
    this.value, {
    super.key,
    required this.builder,
    required this.onRetry,
    this.loading,
    this.rows = 3,
    this.refused,
  });
  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback onRetry;

  /// "Loading your medicines…". Left out: "Loading…".
  final String? loading;

  /// How many lines the shape has.
  final int rows;

  /// What to show for a refusal the screen has an answer for. Null for any other: it is shown as a fault.
  final Widget? Function(String code)? refused;

  @override
  Widget build(BuildContext context) {
    final words = FrameWords.of(context), error = value.error;
    if (value.hasValue) {
      final data = builder(context, value.requireValue);
      if (error is! Failure) return data;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error is Offline)
            EmdStateLine.offline(words.offlineSaved, action: words.tryAgain, onAction: onRetry)
          else
            EmdStateLine(
              words.faultTitle,
              icon: EmdIcons.exclamationTriangle,
              tone: Tone.warn,
              action: words.tryAgain,
              onAction: onRetry,
            ),
          data,
        ],
      );
    }
    if (error == null) return EmdLoading(loading ?? words.loading, slow: words.slow, rows: rows);
    final own = error is Refused ? refused?.call(error.code) : null;
    return own ?? FailureView(error, onRetry: onRetry);
  }
}

/// It could not be loaded.
class FailureView extends StatelessWidget {
  const FailureView(this.error, {super.key, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final words = FrameWords.of(context), offline = error is Offline;
    return EmdError(
      offline ? words.offlineTitle : words.faultTitle,
      words: offline ? words.offlineBody : words.faultBody,
      icon: offline ? EmdIcons.cloudSlash : EmdIcons.exclamationTriangle,
      retry: words.tryAgain,
      onRetry: onRetry,
    );
  }
}

extension SayFailure on BuildContext {
  /// Says in a toast that something was not done. For an action, where nothing on the page changes. [refused] has words for the codes this
  /// action can be refused with.
  void toastFailure(Object error, {String? Function(String code)? refused}) {
    final words = FrameWords.of(this), own = error is Refused ? refused?.call(error.code) : null;
    toast(
      own ?? (error is Offline ? words.offlineTitle : words.faultTitle),
      kind: ToastKind.failed,
      icon: error is Offline ? EmdIcons.cloudSlash : null,
    );
  }
}
