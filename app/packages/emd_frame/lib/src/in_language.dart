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
      child: child,
    );
  }
}

/// A page that can be read in the other language without changing the app: a consent, a notice, a form to sign. [builder] gets the key
/// that switches, for the head of the page.
class ReadInEither extends StatefulWidget {
  const ReadInEither(this.builder, {super.key});
  final Widget Function(BuildContext context, Widget key) builder;

  @override
  State<ReadInEither> createState() => _ReadInEitherState();
}

class _ReadInEitherState extends State<ReadInEither> {
  String? _language;

  @override
  Widget build(BuildContext context) {
    final now = _language ?? Localizations.localeOf(context).languageCode, hindi = now == 'hi';
    return InTongue(
      Locale(now),
      child: Builder(
        builder: (context) => widget.builder(
          context,
          EmdKey.letters(
            hindi ? 'EN' : 'हि',
            label: hindi ? 'Show in English' : 'हिन्दी में देखें',
            onPressed: () => setState(() => _language = hindi ? 'en' : 'hi'),
          ),
        ),
      ),
    );
  }
}

/// Everything below speaks [locale], also the words of the frame and the way to write a day.
class InTongue extends StatelessWidget {
  const InTongue(this.locale, {super.key, required this.child});
  final Locale locale;
  final Widget child;

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    locale: locale,
    child: Builder(
      builder: (context) =>
          InLanguage(words: context.dependOnInheritedWidgetOfExactType<FrameWordsScope>()!.wordsOf, child: child),
    ),
  );
}
