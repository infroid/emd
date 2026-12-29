import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/visit_words.dart';
import '../call_line.dart';
import '../check_controller.dart';

/// The two people of the call, or the person's own picture, and a switch for each thing the call may use.
class DeviceRows extends ConsumerWidget {
  const DeviceRows(
    this.check, {
    super.key,
    required this.line,
    required this.visit,
    required this.joining,
    required this.onCamera,
    required this.onMicrophone,
    required this.onRecording,
  });
  final Check check;
  final CallLine line;
  final Visit visit;

  /// It is time. Otherwise there is nobody on the other side, and nothing to record.
  final bool joining;
  final ValueChanged<bool> onCamera, onMicrophone, onRecording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, me = ref.watch(personProvider).value?.name ?? '', settings = ref.read(phoneToolsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (check.camera == Device.on)
          EmdFinder.wide(
            label: w.visitsOwnPicture,
            child: line.ownPicture ?? EmdAvatar.large(initialsOf(me), pic: pictureOf(me)),
          )
        else if (joining)
          _twoOfYou(context, me),
        _row(context, w.visitsCamera, EmdIcons.cameraVideo, check.camera, onCamera),
        _row(context, w.visitsMicrophone, EmdIcons.mic, check.microphone, onMicrophone),
        if (check.camera == Device.blocked || check.microphone == Device.blocked)
          EmdNote(
            w.visitsBlockedWhy,
            tone: Tone.warn,
            alert: true,
            action: w.fileSettings,
            onAction: settings.openPhoneSettings,
          ),
        if (joining)
          // for a lawyer to confirm: the words of the consent to a recording
          EmdRow(
            w.visitsRecordConsent,
            icon: EmdIcons.recordCircle,
            sub: check.recording ? w.visitsRecordWho(shortName(visit.doctor.name)) : w.visitsOptional,
            end: EmdSwitch(on: check.recording, onChanged: onRecording, label: w.visitsSayRecordConsent),
          ),
      ],
    );
  }

  Widget _twoOfYou(BuildContext context, String me) {
    final w = context.words, who = visit.doctor.name, at = visit.startsAt;
    return EmdWay(
      from: WayEnd(w.visitsYou, pic: pictureOf(me), initials: initialsOf(me)),
      to: WayEnd(
        shortName(who),
        pic: pictureOf(who),
        initials: initialsOf(who),
        sub: at == null ? null : context.say.time(at),
      ),
      ride: Obj.video,
      label: w.visitsSayTwo(who, at == null ? '' : context.say.dayTime(at)),
    );
  }

  Widget _row(BuildContext context, String name, EmdIcon icon, Device now, ValueChanged<bool> onChanged) {
    final w = context.words;
    return EmdRow(
      name,
      icon: icon,
      sub: switch (now) {
        Device.asking => w.visitsAskingPhone,
        Device.blocked => w.visitsBlocked,
        Device.missing => w.visitsMissing(name),
        Device.on || Device.off => null,
      },
      subTone: now == Device.blocked || now == Device.missing ? Tone.warn : Tone.muted,
      end: EmdSwitch(on: now == Device.on, onChanged: now == Device.asking ? null : onChanged, label: name),
    );
  }
}
