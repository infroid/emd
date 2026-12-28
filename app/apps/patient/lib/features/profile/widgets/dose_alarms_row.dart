import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../profile_controller.dart';

/// Asks the phone whether it lets us ring and show messages. When it does not, a switch would only look as if it was on.
Future<bool> mayNotify(BuildContext context, WidgetRef ref) async {
  final w = context.words, tools = ref.read(phoneToolsProvider);
  if (await tools.allow(PhonePermission.notifications)) return true;
  if (context.mounted) {
    context.toast(
      w.profileCantNotify,
      kind: ToastKind.failed,
      icon: EmdIcons.bellSlash,
      action: w.profileSettings,
      onAction: () => unawaited(tools.openPhoneSettings()),
    );
  }
  return false;
}

/// The dose reminders of this phone with one switch. They protect, so they never go silent by one tap: the sheet shows which part of the
/// day falls silent. While none rings, the row says so.
class DoseAlarmsRow extends ConsumerWidget {
  const DoseAlarmsRow({super.key});

  Future<void> _flip(BuildContext context, WidgetRef ref, List<Reminder> ringing) async {
    final w = context.words, all = ref.read(doseSwitch.notifier);
    if (ringing.isEmpty) return await mayNotify(context, ref) ? all.ring() : null;
    final parts = {for (final r in ringing) DayPart.of(r.at)};
    final go = await context.sure(
      w.profileSilenceAsk(ringing.length),
      sub: w.profileSilenceSub,
      signs: [
        for (final part in DayPart.values)
          if (parts.contains(part)) SignItem(w.dayPart(part.name), obj: part.obj),
      ],
      action: w.profileSilence,
      stay: w.profileKeepRinging,
    );
    if (go) all.silence();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(doseRemindersProvider);
    if (all.isEmpty) {
      return EmdRow(
        w.profileMedicines,
        obj: Obj.pillbottle,
        value: w.profileNoneSet,
        valueTone: Tone.muted,
        onPressed: () => context.open('reminders'),
      );
    }
    final ringing = [...all.where((r) => r.on)];
    return EmdRow(
      w.profileMedicines,
      obj: Obj.pillbottle,
      sub: ringing.isEmpty ? w.profileNoDoseRings : null,
      subTone: Tone.warn,
      end: EmdSwitch(
        on: ringing.isNotEmpty,
        label: w.profileSayDoses,
        onChanged: (_) => unawaited(_flip(context, ref, ringing)),
      ),
    );
  }
}
