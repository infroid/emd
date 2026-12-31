import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/research_fit.dart';
import '../privacy_controller.dart';

/// What the app may use, each with a switch. What a switch means stands folded below them.
class PrivacySwitches extends ConsumerWidget {
  const PrivacySwitches({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, on = ref.watch(aiAssistantsProvider).value?.length;
    final adult = ref.watch(isAdultProvider).value ?? true;
    return AsyncView(
      ref.watch(settingsProvider),
      onRetry: () => ref.invalidate(settingsProvider),
      part: true,
      builder: (context, settings) => EmdSlab(
        children: [
          if (adult)
            EmdRow(
              w.privacyAssistants,
              icon: EmdIcons.stars,
              value: on == null ? null : w.privacyAssistantsOn(on),
              onPressed: () => context.open('aiAccess'),
            ),
          EmdRow(w.privacySwitch('lock'), icon: EmdIcons.lock, end: _lock(context, ref)),
          if (adult) EmdRow(w.privacySwitch('reads'), icon: EmdIcons.journalMedical, end: _reads(context, ref)),
          for (final which in PrivacySwitch.values)
            EmdRow(
              w.privacySwitch(which.name),
              icon: _icon(which),
              end: _switch(context, ref, which, settings.privacy.isOn(which)),
            ),
          EmdMore(
            w.privacyDetails,
            children: [
              for (final which in ['lock', if (adult) 'reads', ...PrivacySwitch.values.map((s) => s.name)]) ...[
                Words(w.privacySwitch(which), strong: true),
                Words.small(w.privacySwitchMeans(which)),
                const Gap(),
              ],
              Words.small(w.privacyServers),
            ],
          ),
        ],
      ),
    );
  }

  /// Only who can open the phone may turn it on or off.
  Widget _lock(BuildContext context, WidgetRef ref) => EmdSwitch(
    on: ref.watch(phoneSettingsProvider.select((s) => s.faceLock)),
    label: context.words.privacySwitch('lock'),
    onChanged: (on) async {
      final phone = ref.read(phoneSettingsProvider.notifier);
      if (await ref.read(phoneToolsProvider).unlock()) phone.setFaceLock(on);
    },
  );

  /// The same yes as on the page of the reads. The choice stays on the phone, so nothing is saved on a server.
  Widget _reads(BuildContext context, WidgetRef ref) {
    final keeper = ref.read(readTopicsProvider.notifier);
    return EmdSwitch(
      on: ref.watch(readTopicsProvider)?.fromMedicalId ?? false,
      label: context.words.privacySwitch('reads'),
      onChanged: (on) => on ? keeper.useMedicalId() : keeper.pick(const {}),
    );
  }

  Widget _switch(BuildContext context, WidgetRef ref, PrivacySwitch which, bool on) => EmdSwitch(
    on: on,
    label: context.words.privacySwitch(which.name),
    onChanged: ref.watch(savingSwitchProvider) == null ? (on) => _turn(context, ref, which, on: on) : null,
  );

  Future<void> _turn(BuildContext context, WidgetRef ref, PrivacySwitch which, {required bool on}) async {
    final saving = ref.read(savingSwitchProvider.notifier);
    if (which == PrivacySwitch.research && on) {
      if (await context.sheet<bool>((_) => const _ResearchSheet()) != true) return;
    }
    try {
      await saving.turn(which, on: on);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  EmdIcon _icon(PrivacySwitch which) => switch (which) {
    PrivacySwitch.location => EmdIcons.geoAlt,
    PrivacySwitch.usage => EmdIcons.graphUp,
    PrivacySwitch.research => EmdIcons.people,
  };
}

/// A consent of its own, off until the person says yes. For a lawyer to confirm: the words, the 24 months and the 30 days.
class _ResearchSheet extends StatelessWidget {
  const _ResearchSheet();

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.privacyResearchAsk,
      sub: w.privacyResearchSub,
      foot: [
        EmdButton(w.privacyResearchJoin, onPressed: () => context.closeSheet(true)),
        EmdButton.quiet(w.privacyNotNow, onPressed: context.closeSheet<bool>),
      ],
      children: [
        EmdSigns([
          SignItem(w.privacyResearchNames, obj: Obj.user),
          SignItem(w.privacyResearchKept, obj: Obj.calendar),
          SignItem(w.privacyResearchGone, obj: Obj.bin),
        ]),
      ],
    );
  }
}
