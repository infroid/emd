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
    required this.noInternet,
    required this.mayBeOld,
    required this.refresh,
    required this.needsInternet,
    required this.needsInternetToo,
    required this.faultTitle,
    required this.loadFault,
    required this.faultBody,
    required this.notLoaded,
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
    this.table = const TableWords(),
  });
  final String back, close, loading, slow, cancel, tryAgain;

  /// Something could not be done without a connection, and what to do.
  final String offlineTitle, offlineBody;

  /// The line on every page while there is no connection. [mayBeOld]: there is one again, but the page still shows saved copies.
  final String Function(String? lastAnswer) noInternet, mayBeOld;
  final String refresh;

  /// A page of which the phone has no copy, and a second part of such a page.
  final String needsInternet, needsInternetToo;

  /// A fault on our side: for what the person did, and for a page that was only opened. [notLoaded]: a second part of that page.
  final String faultTitle, loadFault, faultBody, notLoaded;

  /// The three days around now.
  final String today, tomorrow, yesterday;

  /// The person was signed out without asking for it.
  final String sessionEnded;

  /// Setting a time or a day: the button, and what a screen reader calls the wheels.
  final String set, hour, minute, halfOfDay, day, month, year;

  /// What a long table says. An app without tables leaves it out.
  final TableWords table;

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

  /// Opens a sheet over this page, in the language of the page. [builder] returns an `EmdSheet`, or a widget of the feature that builds one.
  Future<T?> sheet<T>(WidgetBuilder builder, {bool canDismiss = true}) {
    final language = Localizations.localeOf(this);
    return showEmdSheet<T>(
      this,
      close: FrameWords.of(this).close,
      canDismiss: canDismiss,
      builder: (context) =>
          Localizations.localeOf(context) == language ? builder(context) : InThatLanguage(language, builder: builder),
    );
  }

  /// Closes the open sheet, with an answer for whoever opened it.
  void closeSheet<T>([T? answer]) => Navigator.of(this).pop(answer);

  /// A few words at the top that go by themselves: what was done. With [action], one word to tap.
  void toast(String words, {ToastKind kind = ToastKind.done, EmdIcon? icon, String? action, VoidCallback? onAction}) =>
      EmdToasts.of(this).show(words, kind: kind, icon: icon, action: action, onAction: onAction);
}
