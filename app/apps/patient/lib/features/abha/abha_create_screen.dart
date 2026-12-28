import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'abha_controller.dart';
import 'widgets/abha_code_step.dart';
import 'widgets/abha_last_steps.dart';
import 'widgets/abha_number_step.dart';
import 'widgets/abha_step.dart';
import 'widgets/abha_way_step.dart';

/// Getting an ABHA, one question at a time: a new one or the one that exists. Back goes one step back, and what was written stays.
class AbhaCreateScreen extends ConsumerWidget {
  const AbhaCreateScreen({super.key, this.auth = false, this.start});

  /// Somebody signs in or signs up with it.
  final bool auth;

  /// `existing`: it is about an ABHA that exists.
  final String? start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arrival = AbhaArrival(guest: auth, linksOnly: start == 'existing'), form = abhaForm(arrival.linksOnly);
    final step = ref.watch(form.select((form) => form.step));
    return PopScope(
      canPop: ref.read(form.notifier).isFirst,
      onPopInvokedWithResult: (gone, _) => gone ? null : ref.read(form.notifier).back(),
      child: ReadInEither(
        (_, languageKey) => switch (step) {
          AbhaStep.way => AbhaWayStep(arrival, languageKey: languageKey),
          AbhaStep.number => AbhaNumberStep(arrival, languageKey: languageKey),
          AbhaStep.code => AbhaCodeStep(arrival, languageKey: languageKey),
          AbhaStep.address => AbhaAddressStep(arrival, languageKey: languageKey),
          AbhaStep.done => AbhaDoneStep(arrival, languageKey: languageKey),
        },
      ),
    );
  }
}
