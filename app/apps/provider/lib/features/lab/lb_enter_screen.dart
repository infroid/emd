import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'lab_controller.dart';
import 'widgets/value_sheets.dart';

/// The results that came from the machine, for the technician to look over. This is the first of two checks: nothing leaves the lab yet.
class LbEnterScreen extends ConsumerStatefulWidget {
  const LbEnterScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<LbEnterScreen> createState() => _LbEnterScreenState();
}

class _LbEnterScreenState extends ConsumerState<LbEnterScreen> with Busy {
  final _typed = <String, double>{};

  Future<void> _save(Tube t) async {
    final w = context.words, me = seatOf(RoleScope.of(context)).person;
    final values = [for (final v in t.values) v.withValue(_typed[v.name] ?? v.value)];
    // a slip of the finger here would call a doctor for nothing, or hide a danger
    for (final v in values.where((v) => v.critical)) {
      if (await context.sheet<bool>((_) => AgainSheet(v)) != true || !mounted) return;
    }
    if (!await attempt(() => ref.read(tubesProvider.notifier).firstCheck(t.id, values, me)) || !mounted) return;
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
        if (t == null || t.values.isEmpty) {
          return [
            Pane([EmdEmpty(w.labNoTube, obj: Obj.lab)]),
          ];
        }
        return [
          Pane(
            [
              EmdRow('${t.name}, ${t.age}', lead: EmdAvatar(t.id), sub: t.tests),
              const Gap(),
              for (final v in t.values) ...[_value(context, v), const Gap()],
              EmdStateLine(w.labFromMachine(t.where ?? ''), icon: EmdIcons.speedometer2),
            ],
            foot: [EmdButton(w.labFirstCheck, onPressed: busy ? null : () => _save(t))],
          ),
        ];
      },
    );
  }

  Widget _value(BuildContext context, LabValue v) {
    final now = _typed[v.name] ?? v.value, off = now < v.lo || now > v.hi, critical = v.withValue(now).critical;
    String n(double x) => context.say.number(x, decimals: 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdField(
          '${v.name}, ${v.unit}',
          start: n(v.value),
          keyboard: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (t) => setState(() {
            final x = double.tryParse(t.replaceAll(',', '.'));
            x == null ? _typed.remove(v.name) : _typed[v.name] = x;
          }),
        ),
        const Gap.s(),
        EmdRange(
          now,
          lo: v.lo,
          hi: v.hi,
          tone: critical ? Tone.bad : (off ? Tone.warn : Tone.plain),
          label: context.words.labRange(n(v.lo), n(v.hi)),
        ),
      ],
    );
  }
}
