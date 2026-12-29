import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'letters_controller.dart';
import 'widgets/letter_paper.dart';

/// Which letter does this patient need? And the ones that were written before.
class DxLettersScreen extends ConsumerWidget {
  const DxLettersScreen({super.key, required this.id, this.name});

  /// The patient.
  final String id;
  final String? name;

  String _about(BuildContext context, Letter l) => switch (l.kind) {
    LetterKind.sick => context.words.papersRestUntil(context.say.date(l.at.indiaDay.add(l.days))),
    LetterKind.fit => l.words,
    LetterKind.referral => l.to,
  };

  Future<void> _read(BuildContext context, Letter l) async {
    final w = context.words;
    final print = await context.sheet<bool>((_) => LetterSheet(l, act: w.print, icon: EmdIcons.printer));
    if ((print ?? false) && context.mounted) context.toast(w.printing);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return CarePage(
      w.papersLetters,
      sub: name,
      value: ref.watch(lettersProvider),
      retry: () => ref.invalidate(lettersProvider),
      panes: (context, all) {
        final before = [
          for (final l in all)
            if (l.person == id) l,
        ];
        return [
          Pane([
            EmdSlab(
              children: [
                for (final k in LetterKind.values)
                  EmdRow(
                    w.papersLetter(k.name),
                    obj: k.obj,
                    sub: w.papersLetterWhat(k.name),
                    onPressed: () => context.open('dxLetter', {'id': id, 'kind': k.name, 'name': ?name}),
                  ),
              ],
            ),
          ]),
          Pane([
            EmdSection(w.papersBefore, first: context.wide),
            if (before.isEmpty)
              Words(w.papersNoLetters, tone: Tone.muted)
            else
              EmdSlab(
                children: [
                  for (final l in before)
                    EmdRow(
                      w.papersLetter(l.kind.name),
                      obj: l.kind.obj,
                      sub: _about(context, l),
                      when: context.say.date(l.at.indiaDay),
                      opens: true,
                      onPressed: () => _read(context, l),
                    ),
                ],
              ),
          ]),
        ];
      },
    );
  }
}
