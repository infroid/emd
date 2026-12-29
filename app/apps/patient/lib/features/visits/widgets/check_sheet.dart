import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/visit_words.dart';
import '../call_line.dart';
import '../check_controller.dart';
import '../visit_controller.dart';
import '../visit_texts.dart';
import 'device_rows.dart';

/// The check, then the call. Nothing goes to the doctor before the person joined.
Future<void> joinVisit(BuildContext context, WidgetRef ref, Visit visit) async {
  final checked = await context.sheet<Checked>((_) => CheckSheet(visit));
  if (checked == null || !context.mounted) return;
  ref.read(checkedProvider).put(visit.id, checked);
  context.open('video', {'id': visit.id});
}

/// Only tries the camera and the microphone.
Future<void> testCall(BuildContext context, Visit visit) =>
    context.sheet<Checked>((_) => CheckSheet(visit, onlyTest: true));

/// The check before a call: camera, microphone and the consent to a recording are off until the person switches them on. Before its time a
/// visit can only be tested. It answers with what was allowed.
class CheckSheet extends ConsumerStatefulWidget {
  const CheckSheet(this.visit, {super.key, this.onlyTest = false});
  final Visit visit;
  final bool onlyTest;

  @override
  ConsumerState<CheckSheet> createState() => _CheckSheetState();
}

class _CheckSheetState extends ConsumerState<CheckSheet> {
  late final _check = checkProvider(this);

  /// Newer than the one of the page, once the server was asked.
  late Visit _visit = widget.visit;

  CheckKeeper get _keeper => ref.read(_check.notifier);

  Future<Visit?> _reach() async {
    try {
      final now = await _keeper.reach(_visit.id);
      if (now != null && mounted) setState(() => _visit = now);
      return now;
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
      return null;
    }
  }

  Future<void> _join() async {
    final now = await _reach();
    if (now == null || !mounted || ref.read(gateProvider(now)) != Gate.open) return;
    context.closeSheet(ref.read(_check).done);
  }

  @override
  Widget build(BuildContext context) {
    final gate = widget.onlyTest ? null : ref.watch(gateProvider(_visit)), check = ref.watch(_check);
    if (gate == Gate.late) return _over(context);
    return EmdSheet(
      title: _title(context, gate),
      sub: _sub(context, gate, check),
      foot: gate == Gate.open
          ? _joinKeys(context, check)
          : [EmdButton(context.words.visitsDone, onPressed: context.closeSheet<Checked>)],
      children: [
        if (check.offline)
          EmdStateLine.offline(
            context.words.visitsOffline,
            action: check.asking ? context.words.visitsChecking : FrameWords.of(context).tryAgain,
            onAction: check.asking ? null : () => unawaited(_reach()),
          ),
        if (gate == Gate.early) ...[
          EmdFacts([
            (context.say.date(_visit.joinFrom!.indiaDay), context.weekdayOf(_visit.joinFrom!.indiaDay)),
            (context.say.time(_visit.joinFrom!), context.words.visitsCallOpens),
          ]),
          const Gap(),
        ],
        DeviceRows(
          check,
          line: _keeper.line,
          visit: _visit,
          joining: gate == Gate.open,
          onCamera: (on) => unawaited(_keeper.camera(on: on)),
          onMicrophone: (on) => unawaited(_keeper.microphone(on: on)),
          onRecording: (on) => _keeper.recording(agreed: on),
        ),
      ],
    );
  }

  String _title(BuildContext context, Gate? gate) => switch (gate) {
    null => context.words.visitsTestTitle,
    Gate.early => context.words.visitsNotYet,
    _ => context.words.visitsReady,
  };

  String _sub(BuildContext context, Gate? gate, Check check) {
    final w = context.words;
    if (gate == null) return w.visitsTestSub;
    if (gate == Gate.early) return w.visitsNotYetSub;
    return check.camera == Device.on ? w.visitsOnlyYou(shortName(_visit.doctor.name)) : w.visitsAllOff;
  }

  List<Widget> _joinKeys(BuildContext context, Check check) {
    final w = context.words, on = check.done;
    final words = check.asking
        ? w.visitsChecking
        : check.offline
        ? w.visitsWaitingNet
        : w.visitsJoinWith([if (on.camera) 'camera', if (on.microphone) 'mic'].join('_'));
    return [
      EmdButton(words, onPressed: check.asking || check.offline ? null : _join),
      EmdButton.quiet(w.visitsNotNow, onPressed: context.closeSheet<Checked>),
    ];
  }

  Widget _over(BuildContext context) {
    final w = context.words, until = _visit.joinUntil;
    return EmdSheet(
      title: w.visitsOver,
      sub: until == null ? null : w.visitsHeldUntil(context.say.time(until)),
      foot: [
        EmdButton(
          w.visitsMessageDoctor,
          onPressed: () => context
            ..closeSheet<Checked>()
            ..open('chat', {'id': _visit.doctor.id}),
        ),
        EmdButton.quiet(FrameWords.of(context).close, onPressed: context.closeSheet<Checked>),
      ],
    );
  }
}
