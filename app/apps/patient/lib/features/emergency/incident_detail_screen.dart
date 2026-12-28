import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'incidents_controller.dart';
import 'sos_controller.dart';
import 'sos_run.dart';
import 'widgets/request_words.dart';
import 'widgets/stop_sharing.dart';

/// One past request: what came of it, and every step with its time.
class IncidentDetailScreen extends ConsumerWidget {
  const IncidentDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, request = ref.watch(pastRequestProvider(id)), r = request.value;
    return EmdPage(
      head: EmdHead(
        r == null ? w.emergencyPast : context.kindOf(r),
        sub: r == null ? null : _when(context, r),
        leading: const BackKey(),
        trailing: [if (r != null) _More(r)],
      ),
      foot: switch (r) {
        _? when r.isOpenSos => EmdFoot(
          children: [EmdButton(w.emergencyOpenIt, onPressed: () => _open(context, ref, r))],
        ),
        _? when r.state == EmergencyRequestState.sharing => EmdFoot(children: [StopSharing(r.id)]),
        _ => null,
      },
      children: [
        AsyncView(
          request,
          onRetry: () => ref.invalidate(emergencyRequestProvider(id)),
          refused: (code) => code == 'not_found' ? EmdEmpty(w.emergencyUnknown, obj: Obj.sos) : null,
          builder: (context, r) => _Story(r),
        ),
      ],
    );
  }

  void _open(BuildContext context, WidgetRef ref, EmergencyRequest r) {
    if (ref.read(sosProvider)?.request?.id != r.id) ref.read(sosProvider.notifier).follow(r);
    context.start('sosPending');
  }
}

String _when(BuildContext context, EmergencyRequest r) =>
    '${context.say.date(r.startedAt.indiaDay)}, ${context.say.time(r.startedAt)}';

class _Story extends StatelessWidget {
  const _Story(this.request);
  final EmergencyRequest request;

  @override
  Widget build(BuildContext context) {
    final w = context.words, r = request;
    final (title, more) = context.outcomeOf(r);
    final note = !usesMock ? null : (isSample(r) ? w.emergencySampleNote : w.emergencyTriedNote);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdMoment(
          title,
          obj: requestObj(r),
          words: more,
          children: [if (note != null) Words.small(note, tone: Tone.warn, center: true)],
        ),
        const Gap(),
        EmdPath([
          for (final e in mainStops(r))
            Station(
              context.eventOf(e),
              icon: eventIcon(e.event),
              state: StationState.done,
              time: _clock(context, e.at),
            ),
        ], label: w.emergencyWhatHappened),
        const Gap(),
        EmdMore(
          w.emergencyDetails,
          children: [
            EmdTimeline([for (final e in r.timeline) Stop(context.eventOf(e), sub: context.say.time(e.at))]),
            const Gap(),
            EmdFactLines([
              FactLine(w.emergencyStatus, context.statusOf(r) ?? w.emergencyState(EmergencyRequestState.ended.name)),
              if (r.kind == EmergencyRequestKind.sos) FactLine(w.emergencyWho, r.answer?.service ?? w.emergencyNobody),
              FactLine(w.emergencyShared, context.itemsOf(r.answer?.accepted ?? r.includes)),
            ]),
            if (usesMock) Words(w.emergencyNoData, tone: Tone.muted),
          ],
        ),
      ],
    );
  }

  /// "6:42". The head says which half of the day it began in, and six stations have no room for more.
  static String _clock(BuildContext context, DateTime at) => context.say.time(at).split(' ').first;
}

/// What is done rarely: a report to give to somebody, and saying that something is wrong.
class _More extends ConsumerWidget {
  const _More(this.request);
  final EmergencyRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return Builder(
      builder: (key) => EmdKey(
        EmdIcons.threeDots,
        label: w.emergencyMore,
        onPressed: () => showEmdMenu(
          key,
          close: w.close,
          items: [
            MenuItem(
              w.emergencyShareReport,
              icon: EmdIcons.download,
              onPressed: () => ref.read(phoneToolsProvider).handOver(_report(context)),
            ),
            MenuItem(
              w.emergencyReportIssue,
              icon: EmdIcons.chatLeftDots,
              onPressed: () => context.open('supportChat', {'topic': context.kindOf(request)}),
            ),
          ],
        ),
      ),
    );
  }

  String _report(BuildContext context) => [
    '${context.kindOf(request)}, ${_when(context, request)}',
    for (final e in request.timeline) '${context.say.time(e.at)}  ${context.eventOf(e)}',
  ].join('\n');
}
