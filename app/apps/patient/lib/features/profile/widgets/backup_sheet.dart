import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Turns the backup on or off. On is a consent of its own: nothing here shares, and sharing never switches it on.
Future<void> askBackup(BuildContext context, WidgetRef ref) async {
  final w = context.words,
      phone = ref.read(phoneSettingsProvider.notifier),
      on = ref.read(phoneSettingsProvider).backup;
  if (on) {
    final go = await context.sure(w.profileBackupOffAsk, sub: w.profileBackupOffSub, action: w.profileBackupOff);
    if (go) phone.setBackup(false);
    if (go && context.mounted) context.toast(w.profileBackupIsOff, kind: ToastKind.news, icon: EmdIcons.lock);
    return;
  }
  if (await context.sheet<bool>((_) => const BackupSheet()) ?? false) phone.setBackup(true);
}

/// For a lawyer to confirm: what this consent has to say, where a copy is kept and how it is erased. No copy is made yet, so the page
/// behind says that instead of promising one.
class BackupSheet extends StatelessWidget {
  const BackupSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.profileBackupAsk,
      sub: w.profileBackupSub,
      foot: [
        EmdButton(w.profileBackupDo, onPressed: () => context.closeSheet(true)),
        EmdButton.quiet(w.profileNotNow, onPressed: context.closeSheet<bool>),
      ],
      children: [
        EmdSigns([
          SignItem(w.profileBackupWhat, obj: Obj.heartmonitor),
          SignItem(w.profileBackupLeaves, obj: Obj.upload),
          SignItem(w.profileBackupNoShare, obj: Obj.key),
        ]),
      ],
    );
  }
}
