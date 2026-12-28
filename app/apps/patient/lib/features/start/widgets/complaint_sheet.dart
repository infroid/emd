import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Who takes a complaint from someone who has no account yet.
class ComplaintSheet extends ConsumerWidget {
  const ComplaintSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.words;
    return EmdSheet(
      title: words.startComplaintTo,
      foot: [EmdButton.secondary(words.close, onPressed: context.closeSheet<void>)],
      children: [
        AsyncView(
          ref.watch(grievanceOfficerProvider),
          onRetry: () => ref.invalidate(grievanceOfficerProvider),
          builder: (context, officer) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdFactLines([
                FactLine(words.startOfficerName, officer.name ?? words.startOfficerNone),
                if (officer.email case final email?) FactLine(words.startEmail, email),
                if (officer.phone case final phone?) FactLine(words.startPhone, phone),
                if (officer.address case final address?) FactLine(words.startOfficerAddress, address),
              ]),
              const Gap(),
              Words(words.startComplaintDays(officer.answerWithinDays)),
              const Gap.s(),
              Words.small(words.startAfterSignIn),
            ],
          ),
        ),
      ],
    );
  }
}
