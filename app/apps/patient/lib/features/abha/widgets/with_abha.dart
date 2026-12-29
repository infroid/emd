import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// The ABHA of the person, once it is loaded. For somebody without one: the way to get it.
class WithAbha extends ConsumerWidget {
  const WithAbha(this.builder, {super.key});
  final Widget Function(BuildContext context, AbhaAccount account) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    ref.watch(abhaProvider),
    onRetry: () => ref.invalidate(abhaProvider),
    builder: (context, abha) => switch (abha.account) {
      final account? => builder(context, account),
      null => const NoAbha(),
    },
  );
}

class NoAbha extends StatelessWidget {
  const NoAbha({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdEmpty(
      w.abhaNone,
      obj: Obj.abha,
      words: w.abhaNoneDo,
      action: w.abhaCreateOrLink,
      onAction: () => context.open('abhaCreate'),
    );
  }
}

/// ABDM hides the ABHA until the person makes it active again, with a code to their mobile.
class PausedNote extends StatelessWidget {
  const PausedNote({super.key});

  @override
  Widget build(BuildContext context) => EmdNote(
    context.words.abhaPaused,
    tone: Tone.warn,
    action: context.words.abhaWake,
    onAction: () => context.open('abhaCreate', {'start': 'existing'}),
  );
}
