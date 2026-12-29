import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/backup_sheet.dart';

/// What lives and works on this phone alone, the copies for when there is no internet, and the one thing that would leave the phone: a
/// backup, off until the person says yes.
class OnPhoneScreen extends ConsumerWidget {
  const OnPhoneScreen({super.key});

  Obj _obj(PhoneSkill skill) => switch (skill) {
    PhoneSkill.trends => Obj.heartmonitor,
    PhoneSkill.readReports => Obj.report,
    PhoneSkill.speech => Obj.mic,
    PhoneSkill.plainWords => Obj.chat,
  };

  void _get(BuildContext context, WidgetRef ref, PhoneSkill skill) {
    ref.read(phoneSkillsProvider.notifier).download(skill);
    context.toast(context.words.profileWifiOnly, kind: ToastKind.news, icon: EmdIcons.download);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, PhoneSkill skill) async {
    final w = context.words, skills = ref.read(phoneSkillsProvider.notifier);
    final go = await context.sure(
      w.profileRemoveAsk(w.profileSkill(skill.name)),
      sub: w.profileRemoveSub,
      action: w.profileRemove,
    );
    if (go) skills.remove(skill);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, skills = ref.watch(phoneSkillsProvider);
    final PhoneSettings(:backup, :keepsCopies) = ref.watch(phoneSettingsProvider);
    return EmdPage(
      head: EmdHead(w.profileThisPhone, leading: const BackKey()),
      children: [
        EmdMoment(w.profileOnlyHere, obj: Obj.mobile, words: w.profileOnlyHereWhy, small: true),
        const Gap.slab(),
        EmdSlab(
          children: [
            for (final MapEntry(key: skill, value: state) in skills.entries)
              // what this phone can not do has no place on a list of what it does
              if (state != SkillState.needsNewerPhone) _skill(context, ref, skill, state),
          ],
        ),
        EmdSection(w.profileNoInternet),
        EmdSlab(
          children: [
            EmdRow(
              w.profileCopies,
              obj: Obj.pdf,
              sub: keepsCopies ? w.profileCopiesOf : w.profileCopiesOff,
              end: EmdSwitch(
                label: w.profileCopies,
                on: keepsCopies,
                onChanged: ref.read(phoneSettingsProvider.notifier).setKeepsCopies,
              ),
            ),
          ],
        ),
        EmdSection(w.profileIfYes),
        EmdSlab(
          children: [
            EmdRow(
              w.profileBackup,
              obj: Obj.lock,
              sub: backup ? w.profileNoCopy : null,
              subTone: Tone.warn,
              value: backup ? w.profileOn : w.profileOff,
              onPressed: () => unawaited(askBackup(context, ref)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _skill(BuildContext context, WidgetRef ref, PhoneSkill skill, SkillState state) {
    final w = context.words, name = w.profileSkill(skill.name), get = state == SkillState.canDownload;
    return EmdRow(
      name,
      obj: _obj(skill),
      value: switch (state) {
        SkillState.ready => w.profileOn,
        SkillState.downloading => w.profileGetting,
        _ => null,
      },
      end: get ? Words(w.profileGet, tone: Tone.act, strong: true) : null,
      say: get ? w.profileSayGet(name) : null,
      onPressed: switch ((skill, state)) {
        (_, SkillState.canDownload) => () => _get(context, ref, skill),
        // the others are part of the app
        (PhoneSkill.speech, SkillState.ready) => () => unawaited(_remove(context, ref, skill)),
        _ => null,
      },
    );
  }
}
