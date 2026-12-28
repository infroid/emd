import 'package:emd_core/emd_core.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import 'go.dart';
import 'in_language.dart';

/// The few words that every screen needs. Each app fills them from its language files, in one place.
@immutable
class FrameWords {
  const FrameWords({
    required this.back,
    required this.close,
    required this.loading,
    required this.slow,
    required this.cancel,
    required this.tryAgain,
    required this.offlineTitle,
    required this.offlineBody,
    required this.offlineSaved,
    required this.faultTitle,
    required this.faultBody,
    required this.today,
    required this.tomorrow,
    required this.yesterday,
    required this.sessionEnded,
    required this.set,
    required this.hour,
    required this.minute,
    required this.halfOfDay,
    required this.day,
    required this.month,
    required this.year,
  });
  final String back, close, loading, slow, cancel, tryAgain;

  /// Nothing to show without a connection, and what to do.
  final String offlineTitle, offlineBody;

  /// The line above saved data: "Offline. Showing the saved copy".
  final String offlineSaved;

  /// A fault on our side.
  final String faultTitle, faultBody;

  /// The three days around now.
  final String today, tomorrow, yesterday;

  /// The person was signed out without asking for it.
  final String sessionEnded;

  /// Setting a time or a day: the button, and what a screen reader calls the wheels.
  final String set, hour, minute, halfOfDay, day, month, year;

  static FrameWords of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<FrameWordsScope>()!.words;
}

class FrameWordsScope extends InheritedWidget {
  const FrameWordsScope({
    super.key,
    required this.words,
    required this.wordsOf,
    required this.say,
    required super.child,
  });
  final FrameWords words;

  /// Finds them again below a change of the language.
  final FrameWords Function(BuildContext context) wordsOf;
  final Say say;

  @override
  bool updateShouldNotify(FrameWordsScope old) => old.words != words || old.say != say;
}

/// The Back key at the start of a head. It goes back, or home when this page was opened from a link.
class BackKey extends StatelessWidget {
  const BackKey({super.key, this.close = false, this.onPressed});

  /// A cross instead of an arrow, for a page that is a step to the side.
  final bool close;

  /// For a page with steps of its own.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final words = FrameWords.of(context);
    return EmdBack(
      label: close ? words.close : words.back,
      close: close,
      onPressed: onPressed ?? () => context.back<void>(),
    );
  }
}

extension OpenSheet on BuildContext {
  /// Writes times, days, money and numbers in the language of the person: `context.say.time(at)`.
  Say get say => dependOnInheritedWidgetOfExactType<FrameWordsScope>()!.say;

  /// Opens a sheet over this page. [builder] returns an `EmdSheet`, or a widget of the feature that builds one. On a page that is read in
  /// the other language the sheet speaks it too.
  Future<T?> sheet<T>(WidgetBuilder builder, {bool canDismiss = true}) {
    final here = Localizations.localeOf(this), same = here == Localizations.localeOf(Navigator.of(this).context);
    return showEmdSheet<T>(
      this,
      close: FrameWords.of(this).close,
      canDismiss: canDismiss,
      builder: same ? builder : (_) => InTongue(here, child: Builder(builder: builder)),
    );
  }

  /// Closes the open sheet, with an answer for whoever opened it.
  void closeSheet<T>([T? answer]) => Navigator.of(this).pop(answer);

  /// A few words at the top that go by themselves: what was done. With [action], one word to tap.
  void toast(String words, {ToastKind kind = ToastKind.done, EmdIcon? icon, String? action, VoidCallback? onAction}) =>
      EmdToasts.of(this).show(words, kind: kind, icon: icon, action: action, onAction: onAction);
}
