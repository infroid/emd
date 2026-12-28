import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/delete_account.dart';
import 'widgets/data_keys.dart';
import 'widgets/sign_out_others.dart';
import 'widgets/switches.dart';
import 'widgets/who_can_see.dart';

/// Who can see my records now, and how do I stop it? Below that my data and what the app may use.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.privacyTitle, leading: const BackKey()),
      children: [
        const WhoCanSee(),
        EmdSection(w.privacyYourData),
        const DataKeys(),
        EmdSection(w.privacySettings),
        const PrivacySwitches(),
        const Gap.group(),
        EmdButton.quiet(w.privacySignOutOthers, onPressed: () => signOutOthers(context, ref)),
        EmdButton.quiet(w.privacyDelete, red: true, onPressed: () => askDeleteAccount(context)),
        Words.small(w.privacyDeleteAlso, center: true),
      ],
    );
  }
}
