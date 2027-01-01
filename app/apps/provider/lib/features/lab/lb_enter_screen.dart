import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'lab_controller.dart';
import 'widgets/value_sheets.dart';

/// One line to fill. [start]: what the machine has sent. Null: it has to be typed.
typedef _Line = ({LabLine line, double? start, double? last});

/// The results of one tube. What the machine has sent is looked over, the rest is typed, and a test without numbers gets words. This is the first
/// of two checks: nothing leaves the lab yet.
class LbEnterScreen extends ConsumerStatefulWidget {
  const LbEnterScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<LbEnterScreen> createState() => _LbEnterScreenState();
}

class _LbEnterScreenState extends ConsumerState<LbEnterScreen> with Busy {
  /// Null: the field was emptied.
  final _typed = <String, double?>{};
  String _said = '';

  List<_Line> _lines(Tube t) => t.values.isEmpty
      ? [for (final l in linesOf(t.tests, sex: t.sex)) (line: l, start: null, last: null)]
      : [for (final v in t.values) (line: v.line, start: v.value, last: v.last)];

  double? _now(_Line l) => _typed.containsKey(l.line.name) ? _typed[l.line.name] : l.start;

  Future<void> _save(Tube t) async {
    final w = context.words, me = seatOf(RoleScope.of(context)).person;
    final values = [for (final l in _lines(t)) l.line.withValue(_now(l)!, last: l.last)];
    final said = _said.trim().isEmpty ? null : _said.trim();
    // a slip of the finger here would call a doctor for nothing, or hide a danger
    for (final v in values.where((v) => v.critical)) {
      if (await context.sheet<bool>((_) => AgainSheet(v)) != true || !mounted) return;
    }
    if (!await attempt(() => ref.read(tubesProvider.notifier).firstCheck(t.id, values, me, inWords: said)) ||
        !mounted) {
      return;
    }
    context
      ..toast(w.labFirstDone)
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labResults,
      value: ref.watch(tubesProvider),
      retry: () => ref.invalidate(tubesProvider),
      panes: (context, all) {
        final t = all.where((t) => t.id == widget.id).firstOrNull;
        if (t == null || (t.values.isEmpty && t.stage != TubeStage.running)) {
          return [
            Pane([EmdEmpty(w.labNoTube, obj: Obj.lab)]),
          ];
        }
        final lines = _lines(t), whole = lines.every((l) => _now(l) != null);
        final ready = lines.isEmpty ? _said.trim().isNotEmpty : whole;
        return [
          Pane(
            [
              EmdRow('${t.name}, ${t.age}', lead: EmdAvatar(t.id), sub: t.tests),
              const Gap(),
              if (lines.isEmpty)
                EmdField(
                  w.labInWords,
                  lines: 3,
                  capitals: TextCapitalization.sentences,
                  onChanged: (said) => setState(() => _said = said),
                ),
              for (final l in lines) ...[_value(context, l), const Gap()],
              if (lines.isNotEmpty && t.age < 18) ...[
                EmdStateLine(w.labGrownUps, icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
                const Gap.s(),
              ],
              if (lines.isNotEmpty)
                EmdStateLine(
                  t.values.isEmpty ? w.labTypeFrom(t.where ?? '') : w.labFromMachine(t.where ?? ''),
                  icon: EmdIcons.speedometer2,
                ),
            ],
            foot: [EmdButton(w.labFirstCheck, onPressed: busy || !ready ? null : () => _save(t))],
          ),
        ];
      },
    );
  }

  Widget _value(BuildContext context, _Line l) {
    final v = l.line, now = _now(l), value = now == null ? null : v.withValue(now);
    String n(double x) => context.say.number(x, decimals: 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdField(
          '${v.name}, ${v.unit}',
          start: l.start == null ? '' : n(l.start!),
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (t) => setState(() => _typed[v.name] = double.tryParse(t.replaceAll(',', '.'))),
        ),
        const Gap.s(),
        if (value == null)
          Words.small(context.words.labRange(n(v.lo), n(v.hi)))
        else
          EmdRange(
            value.value,
            lo: v.lo,
            hi: v.hi,
            tone: value.critical ? Tone.bad : (value.off ? Tone.warn : Tone.plain),
            label: context.words.labRange(n(v.lo), n(v.hi)),
          ),
      ],
    );
  }
}
