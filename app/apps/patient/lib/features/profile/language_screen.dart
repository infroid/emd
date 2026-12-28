import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';

/// The app changes its language at once. The server keeps it for messages and for the next phone.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  /// Each in its own language and letters, with the English name for a screen reader that is set to English.
  static const _languages = [
    (code: AppLanguage.en, name: 'English', letter: 'A', say: 'English'),
    (code: AppLanguage.hi, name: 'हिन्दी', letter: 'अ', say: 'हिन्दी, Hindi'),
  ];

  Future<void> _choose(BuildContext context, WidgetRef ref, AppLanguage language) async {
    final words = lookupAppWords(Locale(language.value)), people = ref.read(personRepository);
    ref.read(languageProvider.notifier).set(language.value);
    try {
      await people.changeSettings(language: language);
      if (context.mounted) context.toast(words.profileLanguageSet);
    } on Failure {
      if (context.mounted) context.toast(words.profileLanguageHere, kind: ToastKind.failed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = Localizations.localeOf(context).languageCode;
    return EmdPage(
      head: EmdHead(w.profileLanguage, leading: const BackKey()),
      children: [
        EmdMoment(w.profileLanguageYours, obj: Obj.translate, words: w.profileLanguageWhat),
        const Gap.group(),
        EmdSlab(
          label: w.profileLanguage,
          choice: true,
          children: [
            for (final l in _languages)
              EmdRow(
                l.name,
                lang: l.code.value,
                say: l.say,
                lead: EmdAvatar(l.letter),
                picked: l.code.value == now,
                onPressed: () => l.code.value == now ? null : _choose(context, ref, l.code),
              ),
          ],
        ),
      ],
    );
  }
}
