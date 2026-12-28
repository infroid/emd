import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'stay_controller.dart';

/// The paper that goes home. Every line says where it comes from, and what nobody has written down is left open for the doctor: the app
/// fills in no gap by itself.
class DxDischargeScreen extends ConsumerStatefulWidget {
  const DxDischargeScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  ConsumerState<DxDischargeScreen> createState() => _DxDischargeScreenState();
}

class _DxDischargeScreenState extends ConsumerState<DxDischargeScreen> {
  static const _lines = [
    ('operation', Obj.surgeon, 'Right hip replacement, 8 Jun', 'Theatre note'),
    ('stay', Obj.bed, 'No fever since 10 Jun', 'Ward chart'),
    ('medicines', Obj.tablet, '4 medicines, 10 to 30 days', 'Orders'),
  ];
  String? _stitches;
  int? _weeks;
  bool _signed = false;

  int get _open => (_stitches == null ? 1 : 0) + (_weeks == null ? 1 : 0);

  Future<void> _fillStitches() async {
    final day = await context.askOne(
      context.words.patientsStitches,
      const ['18 Jun', '20 Jun', '22 Jun'],
      say: (d) => d,
      chosen: _stitches,
    );
    if (day != null) setState(() => _stitches = day);
  }

  Future<void> _chooseWeeks() async {
    final w = context.words;
    final weeks = await context.askOne(
      w.patientsFrame,
      const [4, 6],
      say: w.patientsWeeks,
      sub: (n) => n == 4 ? w.patientsFromOrder : w.patientsFromNote,
      chosen: _weeks,
    );
    if (weeks != null) setState(() => _weeks = weeks);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.patientsSummary,
      sub: '${w.patientsBed(widget.id)}, Arun Tambe, 58',
      value: ref.watch(staysProvider),
      retry: () => ref.invalidate(staysProvider),
      panes: (context, _) => [
        if (_signed)
          Pane([
            EmdMoment(
              w.patientsSummarySigned,
              obj: Obj.home,
              words: w.patientsSummaryWent,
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
                  for (final (key, obj, text, source) in _lines)
                    EmdRow(w.patientsLine(key), obj: obj, fact: text, sub: source),
                  EmdRow(
                    w.patientsStitches,
                    obj: Obj.calendar,
                    fact: _stitches ?? w.patientsNotWritten,
                    subTone: _stitches == null ? Tone.warn : Tone.muted,
                    onPressed: _fillStitches,
                  ),
                  EmdRow(
                    w.patientsFrame,
                    obj: Obj.shoe,
                    fact: _weeks == null ? w.patientsTwoAnswers : w.patientsWeeks(_weeks!),
                    subTone: _weeks == null ? Tone.warn : Tone.muted,
                    onPressed: _chooseWeeks,
                  ),
                ],
              ),
              const Gap(),
              Words.small(w.patientsAiDraft, center: true),
            ],
            flex: 3,
            foot: [
              EmdButton(
                _open == 0 ? w.patientsSignSummary : w.patientsLinesLeft(_open),
                onPressed: _open == 0 ? () => setState(() => _signed = true) : null,
              ),
            ],
          ),
          Pane([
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
          ], flex: 2),
        ],
      ],
    );
  }
}
