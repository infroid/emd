import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The language a person chose on one of the pages about consent. It holds for all of them, and the rest of the app stays as it is.
final consentLanguageProvider = NotifierProvider<ConsentLanguage, String?>(ConsentLanguage.new);

class ConsentLanguage extends Notifier<String?> {
  @override
  String? build() => null;
  void choose(String language) => state = language;
}

/// A page about who can read the records, with the key that switches between English and Hindi.
class ConsentPage extends ConsumerWidget {
  const ConsentPage(this.builder, {super.key});
  final Widget Function(BuildContext context, Widget languageKey) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ReadInEither(
    builder,
    start: ref.watch(consentLanguageProvider),
    onChanged: ref.read(consentLanguageProvider.notifier).choose,
  );
}
