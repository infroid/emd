import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// How to reach the Grievance Officer outside of the app. Says so while nobody is named.
class OfficerSheet extends ConsumerWidget {
  const OfficerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, officer = ref.watch(grievanceOfficerProvider).value, tools = ref.read(phoneToolsProvider);
    final email = officer?.email, phone = officer?.phone;
    final facts = [
      (w.privacyOfficerName, officer?.name),
      (w.privacyOfficerEmail, email),
      (w.privacyOfficerPhone, phone),
      (w.privacyOfficerAddress, officer?.address),
    ];
    return EmdSheet(
      title: w.privacyOfficer,
      foot: [
        if (email != null)
          EmdButton(
            w.privacyOfficerWrite,
            icon: EmdIcons.envelope,
            onPressed: () => unawaited(tools.openPage(Uri(scheme: 'mailto', path: email))),
          ),
        if (phone != null) EmdButton.quiet(w.privacyOfficerCall, onPressed: () => unawaited(tools.call(phone))),
        if (email == null && phone == null) EmdButton.quiet(w.close, onPressed: context.closeSheet<void>),
      ],
      children: [
        if (officer?.name == null) ...[EmdNote(w.privacyOfficerMissing), const Gap()],
        EmdFactLines([for (final (name, value) in facts) FactLine(name, value ?? w.privacyOfficerNone)]),
      ],
    );
  }
}
