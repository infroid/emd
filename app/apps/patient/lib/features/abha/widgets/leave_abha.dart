import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Where an ABHA is deactivated or deleted. For the owner to confirm before the app goes out.
final _abdmSite = Uri.parse('https://abha.abdm.gov.in');

/// Taking the ABHA out of this app. Deactivating and deleting it happen on the site of ABDM, never here.
Future<void> leaveAbha(BuildContext context, WidgetRef ref) async {
  final unlinks = await context.sheet<bool>((_) => const _LeaveSheet());
  if (unlinks == null || !context.mounted) return;
  if (!unlinks) return ref.read(phoneToolsProvider).openPage(_abdmSite);
  final w = context.words;
  final sure = await context.sure(
    w.abhaUnlinkSure,
    signs: [
      SignItem(w.abhaUnlinkKeep, obj: Obj.abha),
      SignItem(w.abhaUnlinkStops, obj: Obj.records),
      SignItem(w.abhaUnlinkGoesOn, obj: Obj.key, tone: Tone.warn),
    ],
    action: w.abhaUnlink,
    stay: w.abhaKeep,
  );
  if (sure && context.mounted) await _unlink(context, ref);
}

Future<void> _unlink(BuildContext context, WidgetRef ref) async {
  try {
    await ref.read(abhaRepository).unlink();
    if (!context.mounted) return;
    context.toast(context.words.abhaUnlinked, icon: EmdIcons.link45deg);
    if (!context.backTo('abhaHub')) context.swap('abhaHub');
  } on Failure catch (e) {
    if (context.mounted) context.toastFailure(e);
  }
}

/// True: unlink it here. False: go to the site of ABDM.
class _LeaveSheet extends StatelessWidget {
  const _LeaveSheet();

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.abhaLeaveTitle,
      foot: [EmdButton.quiet(w.abhaKeep, onPressed: context.closeSheet<bool>)],
      children: [
        EmdRow(
          w.abhaUnlinkHere,
          sub: w.abhaUnlinkHereSub,
          icon: EmdIcons.link45deg,
          onPressed: () => context.closeSheet(true),
        ),
        EmdRow(
          w.abhaDeactivate,
          sub: w.abhaDeactivateSub,
          icon: EmdIcons.pauseCircle,
          onPressed: () => context.closeSheet(false),
        ),
        EmdRow(
          w.abhaDelete,
          sub: w.abhaDeleteSub,
          icon: EmdIcons.trash3,
          danger: true,
          onPressed: () => context.closeSheet(false),
        ),
      ],
    );
  }
}
