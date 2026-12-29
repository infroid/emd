import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../abha_controller.dart';

/// How somebody comes to the pages of getting an ABHA.
@immutable
class AbhaArrival {
  const AbhaArrival({required this.guest, required this.linksOnly});

  /// Signs in or signs up with it, so there is no session yet.
  final bool guest;

  /// The ABHA exists: signing in with it, or making a paused one active again.
  final bool linksOnly;
}

/// One page on the way to an ABHA: the head, and where the person stands.
class AbhaStepPage extends ConsumerWidget {
  const AbhaStepPage(this.arrival, {super.key, required this.languageKey, required this.children, this.foot});
  final AbhaArrival arrival;
  final Widget languageKey;
  final List<Widget> children;
  final Widget? foot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, provider = abhaForm(arrival.linksOnly), form = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final (at, all) = notifier.place;
    return EmdPage(
      head: EmdHead(
        form.linking && form.step != AbhaStep.way ? w.abhaLink : w.abhaCreate,
        leading: BackKey(onPressed: notifier.isFirst ? null : notifier.back),
        trailing: [languageKey],
      ),
      foot: foot,
      children: [
        if (form.step != AbhaStep.done) EmdSteps(at: at, of: all, label: w.abhaStep(at, all)),
        ...children,
      ],
    );
  }
}

/// Says why a step did not work.
void sayStepFailure(BuildContext context, Failure e) {
  final w = context.words;
  context.toastFailure(
    e,
    refused: (code) => switch (code) {
      'id_not_found' => w.abhaNotFound,
      'no_mobile' => w.abhaNoMobile,
      'already_linked' => w.abhaLinkedAlready,
      'consent_missing' => w.abhaTickFirst,
      'too_many_codes' => w.codeTooMany,
      'check_not_verified' => w.abhaCheckOver,
      _ => null,
    },
  );
}
