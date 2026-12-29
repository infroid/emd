import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'frame_words.dart';

/// The words of the frame and the way to write a day, for everything below, in the language that holds here.
class InLanguage extends ConsumerWidget {
  const InLanguage({super.key, required this.words, required this.child});
  final FrameWords Function(BuildContext context) words;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // a new day changes what "today" means
    ref.watch(nowProvider.select((now) => now.indiaDay));
    final w = words(context);
    return FrameWordsScope(
      words: w,
      wordsOf: words,
      say: Say(
        locale: Localizations.localeOf(context).languageCode,
        now: ref.read(clockProvider).now(),
        today: w.today,
        tomorrow: w.tomorrow,
        yesterday: w.yesterday,
      ),
      child: TableScope(words: w.table, child: child),
    );
  }
}

/// What [builder] makes, in [language], whatever the app speaks.
class InThatLanguage extends StatelessWidget {
  const InThatLanguage(this.language, {super.key, required this.builder});
  final Locale language;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    locale: language,
    child: Builder(
      builder: (context) => InLanguage(
        words: context.dependOnInheritedWidgetOfExactType<FrameWordsScope>()!.wordsOf,
        child: Builder(builder: builder),
      ),
    ),
  );
}

/// A page that can be read in the other language without changing the app: a consent, a notice, a form to sign. [builder] gets the key
/// that switches, for the head of the page.
class ReadInEither extends StatefulWidget {
  const ReadInEither(this.builder, {super.key, this.start, this.onChanged});
  final Widget Function(BuildContext context, Widget key) builder;

  /// `en` or `hi`, when the person chose one on another page. A new one changes this page too. [onChanged] says what they choose here.
  final String? start;
  final ValueChanged<String>? onChanged;

  @override
  State<ReadInEither> createState() => _ReadInEitherState();
}

class _ReadInEitherState extends State<ReadInEither> {
  late String? _language = widget.start;

  @override
  void didUpdateWidget(ReadInEither old) {
    super.didUpdateWidget(old);
    if (widget.start != old.start) _language = widget.start;
  }

  void _show(String language) {
    setState(() => _language = language);
    widget.onChanged?.call(language);
  }

  @override
  Widget build(BuildContext context) {
    final now = _language ?? Localizations.localeOf(context).languageCode, hindi = now == 'hi';
    return InThatLanguage(
      Locale(now),
      builder: (context) => widget.builder(
        context,
        EmdKey.letters(
          hindi ? 'EN' : 'हि',
          label: hindi ? 'Show in English' : 'हिन्दी में देखें',
          onPressed: () => _show(hindi ? 'en' : 'hi'),
        ),
      ),
    );
  }
}
