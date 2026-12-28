import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../location_controller.dart';
import '../sos_controller.dart';
import '../sos_run.dart';
import 'call_112.dart';
import 'location_sheet.dart';
import 'sos_details.dart';
import 'sos_moment.dart';
import 'sos_sheets.dart';
import 'sos_trial_box.dart';
import 'who_is_told.dart';

/// Everything after the hold, from sending to closing. One page owns every state, so no address can show help by itself.
class SosRequest extends ConsumerStatefulWidget {
  const SosRequest({super.key, this.pretend = false});

  /// Only in the mock: starts an SOS to look at. With a real server an address must never raise an alarm.
  final bool pretend;

  @override
  ConsumerState<SosRequest> createState() => _SosRequestState();
}

class _SosRequestState extends ConsumerState<SosRequest> {
  /// Stays on the page while it closes.
  SosNow? _last;

  @override
  void initState() {
    super.initState();
    if (!usesMock || !widget.pretend || ref.read(sosProvider) != null) return;
    unawaited(Future.microtask(() => mounted ? ref.read(sosProvider.notifier).start() : null));
  }

  Future<void> _leave() async {
    final now = ref.read(sosNowProvider);
    if (now == null) return context.start('sos');
    if (now.phase == SosPhase.over) return _close();
    final w = context.words, record = await context.sheet<EmergencyRequest>((_) => const CancelSheet());
    if (record == null || !mounted) return;
    context
      ..toast(
        record.answer == null ? w.emergencyCancelledUnanswered : w.emergencyCancelledAnswered,
        kind: ToastKind.news,
        icon: EmdIcons.xCircle,
      )
      ..start('sos');
  }

  void _close() {
    ref.read(sosProvider.notifier).close();
    context.start('sos');
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = _last = ref.watch(sosNowProvider) ?? _last;
    ref.listen(sosNowProvider.select((now) => now?.phase), (_, phase) {
      if (phase != null) announce(context, '${w.emergencyPhase(phase.name)}. ${w.emergencyPhaseSub(phase.name)}');
    });
    final over = now?.phase == SosPhase.over;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) => popped ? null : unawaited(_leave()),
      child: EmdPage(
        notice: false,
        head: EmdHead(
          w.emergencyYours,
          sub: usesMock ? w.emergencyDemo : null,
          leading: BackKey(close: true, onPressed: _leave),
        ),
        foot: EmdFoot(
          children: [
            const Call112(),
            if (now != null) EmdButton.quiet(over ? w.close : w.emergencyCancel, onPressed: _leave),
          ],
        ),
        children: now == null ? const [_None()] : _parts(context, now),
      ),
    );
  }

  /// The person asked for help and may not be able to press again, so it goes out by itself. It is the same alarm: the key stays.
  void _sendWhenBack(int tries) => ref.listen(onlineProvider(tries), (_, online) {
    if (online.value ?? false) unawaited(ref.read(sosProvider.notifier).tryAgain());
  });

  List<Widget> _parts(BuildContext context, SosNow now) {
    final phase = now.phase, id = now.request?.id;
    if (id != null && (phase == SosPhase.waiting || phase == SosPhase.answered)) ref.watch(followMeProvider(id));
    if (phase == SosPhase.offline) _sendWhenBack(now.run.tries);
    return [
      if (now.offline) EmdStateLine.offline(context.words.emergencyMayBeOld),
      SosMoment(now),
      if (phase.failed) const _WaysOn() else if (phase != SosPhase.over) WhoIsTold(now),
      SosDetails(now),
      if (usesMock) const SosTrialBox(),
    ];
  }
}

/// Nobody has it. What else can be done from here.
class _WaysOn extends ConsumerWidget {
  const _WaysOn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, contacts = ref.watch(contactsProvider).value ?? const [];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: EmdSpace.slab),
      child: EmdKeys([
        KeyItem(
          w.tryAgain,
          icon: EmdIcons.arrowClockwise,
          onPressed: () => unawaited(ref.read(sosProvider.notifier).tryAgain()),
        ),
        if (contacts.isNotEmpty)
          KeyItem(
            w.emergencySendSms,
            icon: EmdIcons.chatDots,
            say: w.emergencySaySms,
            onPressed: () => unawaited(_sms(context, ref, [for (final c in contacts) c.phone])),
          ),
        KeyItem(
          w.emergencyLocation,
          icon: EmdIcons.geoAlt,
          say: w.emergencyShareTitle,
          onPressed: () => unawaited(openLocation(context, ref)),
        ),
        KeyItem(
          w.emergencyContacts,
          icon: EmdIcons.people,
          say: w.emergencySayCallContacts,
          onPressed: () => context.open('contacts'),
        ),
      ]),
    );
  }

  /// Opens the messages of the phone. An SMS often gets through when the internet does not. The person sends it.
  Future<void> _sms(BuildContext context, WidgetRef ref, List<String> phones) async {
    final w = context.words, at = (await ref.read(whereabouts).now())?.point;
    final text = at == null
        ? w.emergencySms
        : '${w.emergencySms} ${w.emergencySmsPlace('${at.latitude}, ${at.longitude}')}';
    await ref
        .read(phoneToolsProvider)
        .openPage(Uri(scheme: 'sms', path: phones.join(','), query: 'body=${Uri.encodeComponent(text)}'));
  }
}

/// The page was opened without an SOS.
class _None extends ConsumerWidget {
  const _None();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, still = ref.watch(stillOpenProvider);
    return still == null
        ? EmdEmpty(w.emergencyNone, obj: Obj.sos, action: w.emergencyTitle, onAction: () => context.start('sos'))
        : EmdEmpty(
            w.emergencyOpenFrom(context.say.time(still.startedAt)),
            obj: Obj.sos,
            action: w.emergencyShowIt,
            onAction: () => still.show(ref.read(sosProvider.notifier)),
          );
  }
}
