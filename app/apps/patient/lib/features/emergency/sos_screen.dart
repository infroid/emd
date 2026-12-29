import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/medical_id.dart';
import 'location_controller.dart';
import 'sos_controller.dart';
import 'widgets/call_112.dart';
import 'widgets/location_sheet.dart';
import 'widgets/sos_sheets.dart';
import 'widgets/sos_words.dart';

/// Hold for three seconds to ask for help. 112 is one tap away, also without a connection.
class SosScreen extends ConsumerWidget {
  const SosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, online = ref.watch(onlineProvider(0)).value ?? true;
    final located = ref.watch(placeProvider) == Place.on, still = ref.watch(stillOpenProvider);
    return EmdPage(
      notice: false,
      head: EmdBigHead(
        w.emergencyTitle,
        trailing: EmdKey(EmdIcons.clockHistory, label: w.emergencyPast, onPressed: () => context.open('incidents')),
      ),
      children: [
        if (still != null) ...[_StillOpen(still), const Gap()],
        SosDome(
          words: w.tabSos,
          sub: w.emergencyHold,
          subHeld: w.emergencyLetGo,
          label: w.emergencySaySos,
          small: MediaQuery.sizeOf(context).height < 700,
          onHeld: () => unawaited(_send(context, ref)),
          onTapped: () => unawaited(_ask(context, ref)),
          onAsked: () => unawaited(_ask(context, ref)),
        ),
        const Gap(),
        if (context.tight) ...[const Call112.quiet(), const Gap()],
        Words(online ? w.emergencyNotHelp : w.emergencyOffline, tone: online ? Tone.muted : Tone.warn, center: true),
        if (!online || !located) Words(w.emergencyCallAndSay, tone: online ? Tone.muted : Tone.warn, center: true),
        if (!context.tight) ...[const Gap(), const Call112.quiet()],
        const Gap.slab(),
        const _Keys(),
        const Gap(),
        // 108 and 102 are not the same in every state. For a lawyer to confirm.
        Words.small(w.emergencyNumbers, center: true),
        if (usesMock) Words.small(w.emergencyDemo, center: true),
      ],
    );
  }

  /// A tap, a keyboard and a screen reader cannot hold, so they are asked first.
  Future<void> _ask(BuildContext context, WidgetRef ref) async {
    if (await context.sheet<bool>((_) => const ConfirmSheet()) ?? false) {
      if (context.mounted) await _send(context, ref);
    }
  }

  Future<void> _send(BuildContext context, WidgetRef ref) async {
    final keeper = ref.read(sosProvider.notifier), still = ref.read(stillOpenProvider);
    if (still == null) {
      unawaited(keeper.start(another: true));
    } else if (still.failed) {
      unawaited(keeper.tryAgain());
    } else {
      final choice = await context.sheet<StillOpenChoice>((_) => StillOpenSheet(still.startedAt));
      if (choice == null || !context.mounted) return;
      if (choice == StillOpenChoice.another) unawaited(keeper.start(another: true));
      if (choice == StillOpenChoice.show) still.show(keeper);
    }
    context.start('sosPending');
  }
}

/// One that was sent before and is not closed.
class _StillOpen extends ConsumerWidget {
  const _StillOpen(this.still);
  final StillOpen still;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, time = context.say.time(still.startedAt);
    return EmdStateLine(
      still.failed ? w.emergencyFailedFrom(time) : w.emergencyOpenFrom(time),
      icon: still.failed ? EmdIcons.exclamationTriangle : EmdIcons.broadcast,
      tone: still.failed ? Tone.bad : Tone.act,
      action: w.emergencyShow,
      onAction: () {
        still.show(ref.read(sosProvider.notifier));
        context.start('sosPending');
      },
    );
  }
}

/// What goes with an SOS: who you are, who is told, where you are.
class _Keys extends ConsumerWidget {
  const _Keys();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, medical = ref.watch(medicalIdProvider).value, contacts = ref.watch(contactsProvider).value;
    final place = ref.watch(placeProvider),
        share = ref.watch(openShareProvider),
        on = place == Place.on || share != null;
    if (share != null) ref.watch(followMeProvider(share.id));
    final blood = medical == null ? null : medical.bloodGroup?.sign ?? w.notRecorded;
    return EmdKeys.big([
      KeyItem(
        w.emergencyMedicalId,
        obj: Obj.idcard,
        sub: blood,
        say: medical == null ? null : w.emergencySayMedicalId(blood!, medical.allergies.length),
        onPressed: () => context.open('medical'),
      ),
      KeyItem(
        w.emergencyContacts,
        obj: Obj.people,
        sub: contacts == null ? null : w.emergencySaved(contacts.length),
        tone: contacts?.isEmpty ?? false ? Tone.warn : Tone.muted,
        onPressed: () => context.open('contacts'),
      ),
      KeyItem(
        w.emergencyLocation,
        obj: Obj.pin,
        sub: share == null ? w.emergencyPlaceKey(place.name) : w.emergencySharedUntil(context.say.time(share.endsAt!)),
        tone: on ? Tone.muted : Tone.warn,
        onPressed: () => unawaited(openLocation(context, ref)),
      ),
    ]);
  }
}
