import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';
import 'widgets/email_sheet.dart';
import 'widgets/invite_code_sheet.dart';

/// The door of all staff apps. No password anywhere, and no code by text message.
class StSignInScreen extends ConsumerWidget {
  const StSignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words,
        app = RoleScope.appOf(context),
        hindi = Localizations.localeOf(context).languageCode == 'hi';
    return EmdPage(
      head: EmdHead(
        app == null ? w.entryApp : w.appName(app.name),
        trailing: [
          EmdKey.letters(
            hindi ? 'EN' : 'हि',
            label: hindi ? 'Read in English' : 'हिन्दी में पढ़ें',
            onPressed: () => ref.read(languageProvider.notifier).set(hindi ? 'en' : 'hi'),
          ),
        ],
      ),
      foot: EmdFoot(
        children: [
          // whoever may own a clinic can start one, everybody else is invited
          if (app == null || app == StaffApp.owner || app == StaffApp.doctor) ...[
            EmdButton(w.entryNewClinic, icon: EmdIcons.plusLg, onPressed: () => context.open('suHome')),
            EmdButton.quiet(w.entryHaveInvite, onPressed: () => _invite(context)),
          ] else
            EmdButton(w.entryHaveInvite, onPressed: () => _invite(context)),
        ],
      ),
      children: [
        EmdMoment(w.entryWelcome, obj: app?.obj ?? Obj.hospital),
        const Gap.group(),
        EmdKeys([
          // the pretend server knows everybody
          KeyItem(w.entryPasskey, icon: EmdIcons.fingerprint, onPressed: () => context.open('stWhich')),
          KeyItem('Google', icon: EmdIcons.google, onPressed: () => context.open('stWhich')),
          KeyItem('Apple', icon: EmdIcons.apple, onPressed: () => context.open('stWhich')),
          KeyItem(
            w.entryEmail,
            icon: EmdIcons.envelope,
            onPressed: () async {
              final to = await context.sheet<String>((_) => const EmailSheet());
              if (to != null && context.mounted) context.open('stCode', {'to': to});
            },
          ),
        ]),
        if (usesMock && app == null) ...[
          const Gap.group(),
          EmdSlab(
            children: [EmdRow(w.entrySamples, obj: Obj.people, onPressed: () => context.open('stApps'))],
          ),
        ],
      ],
    );
  }

  static Future<void> _invite(BuildContext context) async {
    final code = await context.sheet<String>((_) => const InviteCodeSheet());
    if (code != null && context.mounted) context.open('stInvite', {'code': code});
  }
}
