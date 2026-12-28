import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'frame_words.dart';
import 'go.dart';
import 'page_faults.dart';

/// Shows something that has to be loaded: the shape of what is coming, the thing itself, or what went wrong and a way on. Data that is
/// already there stays while it is loaded again, with one line above it if that did not work.
class AsyncView<T> extends StatefulWidget {
  const AsyncView(
    this.value, {
    super.key,
    required this.builder,
    required this.onRetry,
    this.loading,
    this.rows = 3,
    this.refused,
    this.part = false,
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

  /// One piece of a page that says enough without it. When there is no internet it only leaves a quiet line.
  final bool part;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  PageFaultsState? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = PageFaults.of(context);
    if (page == _page) return;
    _page?.remove(this);
    _page = page?..add(this);
  }

  @override
  void dispose() {
    _page?.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = FrameWords.of(context), value = widget.value, error = value.error;
    final own = error is Refused && !value.hasValue ? widget.refused?.call(error.code) : null;
    final failed = error is Failure && own == null;
    _page?.report(this, failed ? widget.onRetry : null, quiet: error is Offline && (widget.part || value.hasValue));
    final leads = _page?.leads(this) ?? true;
    if (value.hasValue) {
      final data = widget.builder(context, value.requireValue);
      // without a connection the page has its own line
      if (!failed || !leads || (error is Offline && _page != null)) return data;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdStateLine(
            error is Offline ? words.offlineTitle : words.faultTitle,
            icon: error is Offline ? EmdIcons.cloudSlash : EmdIcons.exclamationTriangle,
            tone: Tone.warn,
            action: words.tryAgain,
            onAction: _page?.tryAgain ?? widget.onRetry,
          ),
          data,
        ],
      );
    }
    if (error == null) return EmdLoading(widget.loading ?? words.loading, slow: words.slow, rows: widget.rows);
    if (own != null) return own;
    if (!leads) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: EmdSpace.gap),
        child: EmdNote(
          error is Offline ? words.needsInternetToo : words.notLoaded,
          icon: error is Offline ? EmdIcons.cloudSlash : EmdIcons.exclamationTriangle,
        ),
      );
    }
    return FailureView(error, onRetry: _page?.tryAgain ?? widget.onRetry);
  }
}

/// It could not be loaded. Without a connection that is nobody's fault, so it has no red, and it shows what still works.
class FailureView extends StatelessWidget {
  const FailureView(this.error, {super.key, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final words = FrameWords.of(context), onPage = PageFaults.of(context) != null;
    final stillWorks = onPage ? EmdRoutes.of(context).stillWorks : null;
    if (error is! Offline) {
      return EmdError(words.faultTitle, words: words.faultBody, retry: words.tryAgain, onRetry: onRetry);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdEmpty(words.needsInternet, icon: EmdIcons.cloudSlash, action: words.tryAgain, onAction: onRetry),
        if (stillWorks != null) stillWorks(context),
      ],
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
