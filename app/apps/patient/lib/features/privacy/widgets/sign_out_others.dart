import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Shows where else the person is signed in, and ends that. This phone stays signed in.
Future<void> signOutOthers(BuildContext context, WidgetRef ref) async {
  final people = ref.read(personRepository), done = context.words.privacySignOutDone;
  if (await context.sheet<bool>((_) => const _SignOutSheet()) != true) return;
  try {
    await people.signOutOtherDevices();
    if (context.mounted) context.toast(done);
  } on Failure catch (e) {
    if (context.mounted) context.toastFailure(e);
  }
}

class _SignOutSheet extends ConsumerWidget {
  const _SignOutSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, devices = ref.watch(devicesProvider);
    final alone = devices.value?.every((d) => d.thisDevice) ?? false;
    return EmdSheet(
      title: alone ? w.privacySignOutNone : w.privacySignOutAsk,
      sub: alone ? null : w.privacySignOutStays,
      foot: [
        if (!alone) EmdButton.danger(w.privacySignOutDo, onPressed: () => context.closeSheet(true)),
        EmdButton.quiet(FrameWords.of(context).close, onPressed: context.closeSheet<bool>),
      ],
      children: [
        if (!alone)
          AsyncView(
            devices,
            rows: 1,
            onRetry: () => ref.invalidate(devicesProvider),
            builder: (context, all) => EmdSlab(
              children: [
                for (final d in all.where((d) => !d.thisDevice))
                  EmdRow(d.name, obj: Obj.mobile, sub: w.privacySignOutLast(context.say.day(d.lastUsedAt))),
              ],
            ),
          ),
      ],
    );
  }
}
