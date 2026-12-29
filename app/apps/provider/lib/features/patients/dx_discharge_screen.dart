import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/leavers.dart';
import '../../shared/orders.dart';
import 'stay_controller.dart';
import 'widgets/leave_lines.dart';

export 'widgets/leave_lines.dart' show LeaveKind;

/// The paper that ends a stay: home, to another hospital, against the advice of the doctor, or after a death. Every line says where it comes
/// from, and what nobody has written down is left open for the doctor: the app fills in no gap by itself. What each paper needs is for a
/// clinician and a lawyer to confirm.
class DxDischargeScreen extends ConsumerStatefulWidget {
  const DxDischargeScreen({super.key, required this.id, this.kind = LeaveKind.home});

  /// The bed.
  final String id;
  final LeaveKind kind;

  @override
  ConsumerState<DxDischargeScreen> createState() => _DxDischargeScreenState();
}

class _DxDischargeScreenState extends ConsumerState<DxDischargeScreen> with Busy {
  /// What the doctor has filled in, by the name of the line.
  final _filled = <String, String>{};
  bool _signed = false;

  /// The patient of the sample whose chart holds two answers for the walking frame.
  bool get _hip => widget.id == '318' && widget.kind == LeaveKind.home;

  List<LeaveLine> get _lines => _hip ? hipLines : linesFor(widget.kind);
  int get _open => _lines.where((l) => _filled[l.key] == null).length;

  Future<void> _fill(LeaveLine line) async {
    final said = await askLeaveLine(context, line, _filled[line.key]);
    if (said != null && mounted) setState(() => _filled[line.key] = said);
  }

  Future<void> _sign(Stay s) async {
    final news = context.words.patientsLeaveNews(widget.kind.name);
    final ok = await attempt(() async {
      await ref.read(staysProvider.notifier).leaves(s.bed, news);
      final leavers = ref.read(leaversProvider.notifier);
      await leavers.add(s.bed, s.name);
      await leavers.clear(s.bed, HoldKind.summary);
    });
    if (ok && mounted) setState(() => _signed = true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, s = ref.watch(staysProvider).value?.where((s) => s.bed == widget.id).firstOrNull;
    ref.watch(leaversProvider);
    final running = ref
        .watch(wardOrdersProvider)
        .value
        ?.where((o) => o.bed == widget.id && o.isMedicine && o.runs)
        .length;
    return CarePage(
      w.patientsPaper(widget.kind.name),
      sub: s == null ? w.patientsBed(widget.id) : '${w.patientsBed(widget.id)}, ${s.name}, ${s.age}',
      value: ref.watch(staysProvider),
      retry: () => ref.invalidate(staysProvider),
      panes: (context, _) => [
        if (s == null)
          Pane([EmdEmpty(w.patientsNoBeds, obj: Obj.bed)])
        else if (_signed)
          Pane([
            EmdMoment(
              w.patientsPaperSigned(widget.kind.name),
              obj: widget.kind == LeaveKind.died ? Obj.report : Obj.door,
              words: w.patientsPaperWent(widget.kind.name),
              children: [EmdButton(w.done, onPressed: () => context.back<void>())],
            ),
          ])
        else ...[
          Pane(
            [
              if (_open > 0) ...[
                EmdStateLine(w.patientsOpenLines(_open), icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
                const Gap(),
              ],
              EmdSlab(
                children: [
                  for (final (key, obj, text, source) in _known(w, s, running ?? 0))
                    EmdRow(w.patientsLine(key), obj: obj, fact: text, sub: source),
                  for (final l in _lines)
                    EmdRow(
                      w.patientsLeaveLine(l.key),
                      obj: l.obj,
                      fact: _filled[l.key] ?? (l.key == 'frame' ? w.patientsTwoAnswers : w.patientsNotWritten),
                      subTone: _filled[l.key] == null ? Tone.warn : Tone.muted,
                      onPressed: () => _fill(l),
                    ),
                ],
              ),
              const Gap(),
              Words.small(_hip ? w.patientsAiDraft : w.patientsFromChart, center: true),
            ],
            flex: 3,
            foot: [
              EmdButton(
                _open == 0 ? w.patientsSignSummary : w.patientsLinesLeft(_open),
                onPressed: _open == 0 && !busy ? () => _sign(s) : null,
              ),
            ],
          ),
          if (_hip) _after(context),
        ],
      ],
    );
  }

  /// What the chart holds already, with its source.
  List<(String, Obj, String, String)> _known(AppWords w, Stay s, int running) => _hip
      ? const [
          ('operation', Obj.surgeon, 'Right hip replacement, 8 Jun', 'Theatre note'),
          ('stay', Obj.bed, 'No fever since 10 Jun', 'Ward chart'),
          ('medicines', Obj.tablet, '4 medicines, 10 to 30 days', 'Orders'),
        ]
      : [
          ('stay', Obj.bed, '${s.why}, ${w.patientsDay(s.day)}', w.patientsWardChart),
          if (widget.kind != LeaveKind.died) ('medicines', Obj.tablet, w.patientsRunning(running), w.patientsOrders),
        ];

  Pane _after(BuildContext context) {
    final w = context.words;
    return Pane([
      EmdSection(w.patientsAfterHome, first: context.wide),
      EmdSlab.pad(
        children: [
          EmdTimeline([
            Stop(w.patientsDay(3), sub: w.patientsAfter3, state: StopState.todo),
            Stop(w.patientsDay(14), sub: w.patientsAfter14, state: StopState.todo),
            Stop(w.patientsWeek(6), sub: w.patientsAfter42, state: StopState.todo),
          ]),
        ],
      ),
    ], flex: 2);
  }
}
