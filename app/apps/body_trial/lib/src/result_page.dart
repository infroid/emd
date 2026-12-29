import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'result.dart';
import 'steps.dart';

/// What the phone measured and what the person felt, with one key that copies it all.
class ResultPage extends StatelessWidget {
  const ResultPage(this.result, {super.key});
  final TrialResult result;

  @override
  Widget build(BuildContext context) {
    final r = result, a = r.all;
    return EmdPage(
      head: const EmdHead('Result'),
      foot: EmdFoot(
        note: 'Paste it in the thread about the body map.',
        children: [EmdButton('Copy the result', icon: EmdIcons.files, onPressed: () => _copy(context))],
      ),
      children: [
        if (r.failed == null) ...[
          const EmdSection('The phone', first: true),
          EmdSlab(
            children: [
              _line('Smooth', '${a.smooth.round()} of 100', r.smoothEnough, 'at least 95'),
              _line('Longest wait', '${a.longest.round()} ms', r.noFreeze, 'under 50 ms'),
              _line('First picture', '${r.first?.inMilliseconds ?? '?'} ms', r.soonEnough, 'under 1000 ms'),
              if (r.staysFast case final fast?)
                _line('After 3 minutes', fast ? 'Not slower' : 'Slower', fast, 'not slower'),
            ],
          ),
        ] else
          const Words('This phone could not draw the body in 3D.', center: true),
        const EmdSection('You'),
        EmdSlab(children: [for (final s in TrialStep.values) EmdRow(s.words, value: r.feels[s]?.words ?? 'Not asked')]),
        const Gap.group(),
        const Words.small('No clinician has checked this body yet.', center: true),
        const Gap.s(),
        const Words.small(bodyCredit, center: true),
      ],
    );
  }

  Widget _line(String name, String value, bool good, String goal) =>
      EmdRow(name, sub: good ? 'Good' : 'Goal: $goal', subTone: good ? Tone.muted : Tone.warn, value: value);

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: result.text));
    if (context.mounted) EmdToasts.of(context).show('Copied');
  }
}
