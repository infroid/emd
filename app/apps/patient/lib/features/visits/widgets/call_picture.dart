import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/every_second.dart';
import '../call_controller.dart';
import '../call_line.dart';
import 'call_more.dart';

/// The two of them, how long they have been talking, and whether it is recorded.
class CallPicture extends ConsumerWidget {
  const CallPicture(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = videoCallProvider(visit.id), call = ref.watch(provider), line = ref.read(provider.notifier).line;
    final w = context.words, me = ref.watch(personProvider).value?.name ?? '', seen = call.camera == Device.on;
    final offer = call.soundOnly == SoundOnly.offered && call.stage == CallStage.on, less = offer || call.captions;
    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.topEnd,
          child: EmdSelf(
            label: seen ? w.visitsCameraOn : w.visitsCameraOff,
            child: seen
                ? line.ownPicture ?? EmdAvatar(initialsOf(me), pic: pictureOf(me), size: 64)
                : const Ic(EmdIcons.cameraVideoOff),
          ),
        ),
        const Gap(),
        line.doctorPicture ??
            EmdFace(initialsOf(visit.doctor.name), pic: pictureOf(visit.doctor.name), size: less ? 128 : 200),
        const Gap.slab(),
        Words.title(visit.doctor.name, center: true),
        const Gap.s(),
        _State(call),
        _Recording(visit.id, call),
        if (call.stage == CallStage.on && call.soundOnly == SoundOnly.yes)
          WordLink(w.visitsVideoAgain, onPressed: () => unawaited(ref.read(provider.notifier).camera(on: true))),
        if (call.captions) ...[const Gap(), _Captions(call)],
        if (offer) ...[const Gap.slab(), _WeakLine(ref.read(provider.notifier))],
      ],
    );
  }
}

/// How long the call has gone on. Before that, what it is waiting for.
class _State extends StatelessWidget {
  const _State(this.call);
  final Call call;

  @override
  Widget build(BuildContext context) {
    final w = context.words, since = call.since;
    if (call.stage == CallStage.on && since != null) {
      return EverySecond((context, now) {
        final time = runningTime(now.difference(since).inSeconds);
        return Words(call.soundOnly == SoundOnly.yes ? w.visitsTimeSound(time) : time, tone: Tone.muted);
      });
    }
    return Semantics(
      liveRegion: true,
      child: Words(call.stage == CallStage.waiting ? w.visitsWaiting : w.visitsConnecting, tone: Tone.muted),
    );
  }
}

class _Recording extends ConsumerWidget {
  const _Recording(this.visitId, this.call);
  final String visitId;
  final Call call;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, on = call.recording;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: EmdSpace.s,
      children: [
        Semantics(
          liveRegion: true,
          child: EmdStatus(on ? w.visitsRecording : w.visitsNotRecording, tone: on ? Tone.warn : Tone.muted),
        ),
        if (call.mayRecord)
          WordLink(
            on ? w.visitsStop : w.visitsStart,
            label: on ? w.visitsStopRecording : w.visitsStartRecording,
            onPressed: () async {
              try {
                await ref.read(videoCallProvider(visitId).notifier).record(on: !on);
              } on Failure catch (e) {
                if (context.mounted) context.toastFailure(e);
              }
            },
          ),
      ],
    );
  }
}

/// What is being said, written by a machine. In the language of the app first.
class _Captions extends StatelessWidget {
  const _Captions(this.call);
  final Call call;

  @override
  Widget build(BuildContext context) {
    final w = context.words, own = context.say.locale, other = own == 'hi' ? 'en' : 'hi';
    final first = call.said[own], second = call.said[other];
    return Column(
      spacing: EmdSpace.s,
      children: [
        Words(call.stage == CallStage.on ? first ?? '…' : w.visitsCaptionsSoon, center: true),
        if (call.both && second != null) Words(second, lang: other, center: true),
        Words.small(call.both ? w.visitsAutoTranslation : w.visitsAutoCaptions, center: true),
      ],
    );
  }
}

class _WeakLine extends StatelessWidget {
  const _WeakLine(this.keeper);
  final CallKeeper keeper;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSlab.pad(
      children: [
        EmdNote(w.visitsWeakSub, title: w.visitsWeak, tone: Tone.warn, alert: true),
        const Gap(),
        EmdButtons([
          EmdButton.secondary(w.visitsKeepVideo, small: true, onPressed: () => unawaited(keeper.soundOnly(yes: false))),
          EmdButton(w.visitsSoundOnly, small: true, onPressed: () => unawaited(keeper.soundOnly(yes: true))),
        ]),
      ],
    );
  }
}

/// Microphone, camera, everything else, and the end of the call.
class CallKeys extends ConsumerWidget {
  const CallKeys(this.visit, {super.key, required this.onEnd});
  final Visit visit;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, provider = videoCallProvider(visit.id), call = ref.watch(provider);
    final keeper = ref.read(provider.notifier), ready = call.stage == CallStage.on || call.stage == CallStage.waiting;
    final mic = call.microphone == Device.on, camera = call.camera == Device.on;
    Future<void> flip(Future<void> Function() change, Device Function(Call) of) async {
      await change();
      if (context.mounted && of(ref.read(provider)) == Device.blocked) {
        context.toast(w.visitsBlocked, kind: ToastKind.failed);
      }
    }

    return EmdFoot(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            EmdKey(
              mic ? EmdIcons.mic : EmdIcons.micMute,
              on: mic,
              size: 60,
              label: w.visitsMicrophone,
              onPressed: ready ? () => unawaited(flip(() => keeper.microphone(on: !mic), (c) => c.microphone)) : null,
            ),
            EmdKey(
              camera ? EmdIcons.cameraVideo : EmdIcons.cameraVideoOff,
              on: camera,
              size: 60,
              label: w.visitsCamera,
              onPressed: ready ? () => unawaited(flip(() => keeper.camera(on: !camera), (c) => c.camera)) : null,
            ),
            EmdKey(
              EmdIcons.threeDots,
              size: 60,
              label: w.visitsCallMore,
              onPressed: () => context.sheet<void>((_) => EmdNight(child: CallMore(visit))),
            ),
            EmdKey(EmdIcons.telephoneX, kind: KeyKind.end, size: 60, label: w.visitsEndCall, onPressed: onEnd),
          ],
        ),
      ],
    );
  }
}
