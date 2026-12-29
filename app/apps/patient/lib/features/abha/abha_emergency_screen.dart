import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/emergency_sheet.dart';
import 'widgets/with_abha.dart';

/// Whether a verified doctor or hospital may ask for four facts in an emergency. ABDM calls it Break the Glass. Off until it is turned on.
///
/// For a lawyer to confirm: every line that says what can be read, for how long, and what cannot be taken back.
class AbhaEmergencyScreen extends ConsumerWidget {
  const AbhaEmergencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ReadInEither((context, languageKey) {
    final access = ref.watch(emergencyAccessProvider);
    return EmdPage(
      head: EmdHead(context.words.abhaEmergencyTitle, leading: const BackKey(), trailing: [languageKey]),
      children: [
        WithAbha(
          (_, _) => AsyncView(
            access,
            onRetry: () => ref.invalidate(emergencyAccessProvider),
            builder: (_, access) => _Setting(access),
          ),
        ),
      ],
    );
  });
}

class _Setting extends ConsumerStatefulWidget {
  const _Setting(this.access);
  final EmergencyAccess access;

  @override
  ConsumerState<_Setting> createState() => _SettingState();
}

class _SettingState extends ConsumerState<_Setting> {
  var _busy = false;

  /// The switch alone never turns it on: that takes the sheet and an unlocked phone. Off is at once.
  Future<void> _set(bool on) async {
    final w = context.words;
    if (on) {
      final language = Localizations.localeOf(context);
      final done = await context.sheet<bool>(
        (_) => InThatLanguage(language, builder: (_) => EmergencySheet(widget.access)),
      );
      if ((done ?? false) && mounted) context.toast(w.abhaEmergencyIsOn, icon: EmdIcons.shieldCheck);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(emergencyRepository).turnOffAccess();
      if (mounted) context.toast(w.abhaEmergencyIsOff, kind: ToastKind.news, icon: EmdIcons.shieldLock);
    } on Failure catch (e) {
      if (mounted) {
        context.toast(switch (e) {
          Offline() => w.abhaEmergencyStillOnOffline,
          TooSlow() => w.abhaEmergencyMaybeOn,
          _ => w.abhaEmergencyStillOn,
        }, kind: ToastKind.failed);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = widget.access, on = a.enabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdMoment(
          on ? w.abhaEmergencyOpen : w.abhaEmergencyClosed,
          obj: on ? Obj.unlock : Obj.lock,
          words: on ? w.abhaEmergencyOpenSub : w.abhaEmergencyClosedSub,
          small: true,
        ),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(
              w.abhaEmergencyAllow,
              sub: on ? w.abhaEmergencyLasts(lengthOf(context, a.lasts, a.until)) : null,
              end: EmdSwitch(on: on, onChanged: _busy ? null : _set, label: w.abhaEmergencyAllow),
            ),
          ],
        ),
        EmdSection(on ? w.abhaEmergencyCanRead : w.abhaEmergencyIfAllowed),
        const EmergencyFacts(),
        const Gap(),
        Words.small(w.abhaEmergencyNotThese, center: true),
        const Gap.slab(),
        EmdNote(w.abhaEmergencyTold, icon: EmdIcons.bell),
        const Gap(),
        EmdNote(on ? w.abhaConsentRecall : w.abhaConsentRecallLater, icon: EmdIcons.infoCircle),
        EmdSection(
          w.abhaEmergencyChanges,
          action: w.abhaConsentHistory,
          say: w.abhaEmergencySayHistory,
          onAction: () => context.open('abhaConsent', {'tab': 'history'}),
        ),
        if (a.log.isEmpty)
          Words(w.abhaEmergencyNoChanges, tone: Tone.muted)
        else
          EmdSlab(children: [for (final change in a.log) _changed(context, change)]),
      ],
    );
  }

  static Widget _changed(BuildContext context, EmergencyAccessChange change) {
    final lasts = change.lasts;
    return EmdRow(
      context.words.abhaEmergencyChange(change.change.name),
      sub: [context.say.dayTime(change.at), if (lasts != null) lengthOf(context, lasts, change.until)].join(', '),
    );
  }
}

/// "24 hours", "7 days" or "Until 14 Jun, 6:00 PM".
String lengthOf(BuildContext context, EmergencyAccessLength lasts, DateTime? until) => until == null
    ? context.words.abhaEmergencyLength(lasts.name)
    : context.words.abhaEmergencyUntil(context.say.dayTime(until));
