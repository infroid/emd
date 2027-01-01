import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/leavers.dart';
import '../../shared/orders.dart';
import '../../shared/role.dart';
import '../../shared/stays.dart';
import 'ended_stays.dart';
import 'widgets/leave_lines.dart';

export 'widgets/leave_lines.dart' show LeaveKind;

/// The paper that ends a stay: home, to another hospital, against the advice of the doctor, or after a death. Every line says where it comes
/// from, and what nobody has written down is left open for the doctor: the app fills in no gap by itself. What each paper needs is for a
/// clinician and a lawyer to confirm.
class DxDischargeScreen extends ConsumerStatefulWidget {
  const DxDischargeScreen({super.key, required this.id, this.kind = LeaveKind.home, this.paper});

  /// The bed.
  final String id;
  final LeaveKind kind;

  /// A paper that is signed already, to be read again.
  final String? paper;

  @override
  ConsumerState<DxDischargeScreen> createState() => _DxDischargeScreenState();
}

class _DxDischargeScreenState extends ConsumerState<DxDischargeScreen> with Busy {
  /// What the doctor has filled in, by the name of the line.
  final _filled = <String, String>{};

  /// Who it was: after the signature they are not on the round any more.
  Stay? _signed;

  /// The patient of the sample whose chart holds two answers for the walking frame.
  bool get _hip => widget.id == '318' && widget.kind == LeaveKind.home;

  List<LeaveLine> get _lines => _hip ? hipLines : linesFor(widget.kind);
  int get _open => _lines.where((l) => _filled[l.key] == null).length;

  Future<void> _fill(LeaveLine line) async {
    final said = await askLeaveLine(context, line, _filled[line.key]);
    if (said != null && mounted) setState(() => _filled[line.key] = said);
  }

  /// The paper is signed, the bed leaves the round. After a death every order ends at once. Otherwise they go on until the patient leaves the
  /// bed, so that nobody misses a dose while they wait. Which orders end when is for a clinician to confirm.
  Future<void> _sign(Stay s, List<(Obj, String, String)> lines) async {
    final w = context.words, kind = widget.kind, died = kind == LeaveKind.died;
    final sure = await context.sure(
      w.patientsSignFor('${s.name}, ${s.age}'),
      sub: '${w.patientsBed(s.bed)}, ${w.patientsLeaveNews(kind.name)}',
      signs: [
        SignItem(w.patientsEnds(kind.name), obj: Obj.pillbottle),
        SignItem(w.patientsComesOff, obj: Obj.bed),
      ],
      action: w.patientsSignSummary,
    );
    if (!sure || !mounted) return;
    final by = seatOf(RoleScope.of(context)).person, at = ref.read(clockProvider).now();
    final ok = await attempt(() async {
      await ref.read(endedStaysProvider.notifier).add(EndedStay(s, kind, lines, by: by, at: at));
      if (died) await ref.read(wardOrdersProvider.notifier).endAll(s.bed, w.patientsLeaveNews(kind.name), by, at);
      final leavers = ref.read(leaversProvider.notifier);
      await leavers.add(s.bed, s.name, medicines: !died);
      await leavers.clear(s.bed, HoldKind.summary);
      _signed = s;
      await ref.read(roundProvider.notifier).off(s.bed);
    });
    if (mounted) setState(() => _signed = ok ? s : null);
  }

  int get _running =>
      [...?ref.watch(wardOrdersProvider).value?.where((o) => o.bed == widget.id && o.isMedicine && o.runs)].length;

  @override
  Widget build(BuildContext context) {
    final w = context.words, ended = ref.watch(endedStaysProvider).value ?? const <EndedStay>[];
    final paper = ended.where((e) => e.id == widget.paper).firstOrNull;
    final s = paper?.stay ?? _signed ?? ref.watch(roundProvider).value?.where((s) => s.bed == widget.id).firstOrNull;
    final known = [
      if (s != null)
        for (final (key, obj, text, source) in _known(w, s, _running)) (obj, w.patientsLine(key), text, source),
    ];
    ref
      ..watch(roundProvider)
      ..watch(leaversProvider);
    return CarePage(
      w.patientsPaper((paper?.kind ?? widget.kind).name),
      sub: s == null ? w.patientsBed(widget.id) : '${w.patientsBed(widget.id)}, ${s.name}, ${s.age}',
      value: ref.watch(roundProvider),
      retry: () => ref.invalidate(roundProvider),
      panes: (context, _) => [
        if (s == null)
          Pane([EndedRows(bed: widget.id)])
        else if (paper != null)
          Pane([EndedPaper(paper)])
        else if (_signed != null)
          Pane([
            EmdMoment(
              w.patientsPaperSigned(widget.kind.name),
              obj: widget.kind == LeaveKind.died ? Obj.report : Obj.door,
              words: widget.kind == LeaveKind.died ? w.patientsMetByPerson : null,
              children: [EmdButton(w.done, onPressed: () => context.start('dxRound'))],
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
                  for (final (obj, name, text, source) in known) EmdRow(name, obj: obj, fact: text, sub: source),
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
              if (_hip) ...[const Gap(), Words.small(w.patientsAiDraft, center: true)],
            ],
            flex: 3,
            foot: [
              EmdButton(
                _open == 0 ? w.patientsSignSummary : w.patientsLinesLeft(_open),
                onPressed: _open > 0 || busy
                    ? null
                    : () => _sign(s, [
                        for (final (obj, name, text, _) in known) (obj, name, text),
                        for (final l in _lines) (l.obj, w.patientsLeaveLine(l.key), _filled[l.key]!),
                      ]),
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
