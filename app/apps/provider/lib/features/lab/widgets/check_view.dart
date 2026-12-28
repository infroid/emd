import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../lab_controller.dart';

/// What the pathologist signs: each value on its range, beside the one of the last time.
class CheckView extends ConsumerWidget {
  const CheckView(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, t = ref.watch(tubesProvider).requireValue.where((t) => t.id == id).firstOrNull;
    if (t == null || t.values.isEmpty) return EmdEmpty(w.labNoTube, obj: Obj.lab);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Words.title('${t.name}, ${t.age}'),
        Words.small('${t.tests}, ${w.sex(t.sex)}'),
        const Gap(),
        if (t.critical) ...[
          EmdSlab(
            children: [
              EmdRow(
                t.called ? w.labDoctorKnows : w.labCallFirst,
                obj: Obj.phone,
                sub: t.called ? 'Dr. Arjun Kulkarni, 1:05 PM' : null,
                subTone: Tone.act,
                acts: !t.called,
                onPressed: t.called ? null : () => context.open('lbCallNow', {'id': t.id}),
              ),
            ],
          ),
          const Gap(),
        ],
        EmdSlab.pad(
          children: [
            for (final (i, v) in t.values.indexed) ...[if (i > 0) const Gap.slab(), _Value(v)],
          ],
        ),
        const Gap(),
        EmdStateLine(w.labFirstBy(t.by ?? ''), icon: EmdIcons.check2, tone: Tone.act),
      ],
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.v);
  final LabValue v;

  @override
  Widget build(BuildContext context) {
    final w = context.words, tone = v.critical ? Tone.bad : (v.off ? Tone.warn : Tone.plain);
    String n(double x) => context.say.number(x, decimals: 1);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            start: Words(v.name, strong: true),
            end: Words('${n(v.value)} ${v.unit}', strong: true, tone: tone),
          ),
          const Gap.s(),
          EmdRange(v.value, lo: v.lo, hi: v.hi, tone: tone, label: w.labRange(n(v.lo), n(v.hi))),
          const Gap.s(),
          if (v.last != null) Words.small(w.labLast(n(v.last!))),
        ],
      ),
    );
  }
}

/// Release, or back to the technician. A critical value is released only after a doctor was reached.
class CheckActs extends ConsumerStatefulWidget {
  const CheckActs(this.id, {super.key});
  final String id;

  @override
  ConsumerState<CheckActs> createState() => _CheckActsState();
}

class _CheckActsState extends ConsumerState<CheckActs> with Busy {
  Future<void> _move(TubeStage to, String said) async {
    if (await attempt(() => ref.read(tubesProvider.notifier).move(widget.id, to)) && mounted) {
      context
        ..toast(said)
        ..backIfPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = ref.watch(tubesProvider).requireValue.where((t) => t.id == widget.id).firstOrNull;
    if (t == null) return const SizedBox();
    final locked = t.critical && !t.called;
    return EmdButtons([
      EmdButton.secondary(w.labRunAgain, onPressed: busy ? null : () => _move(TubeStage.running, w.labRunsAgain)),
      EmdButton(w.labSign, onPressed: busy || locked ? null : () => _move(TubeStage.released, w.labIsReleased)),
    ]);
  }
}

extension on BuildContext {
  /// On a phone the report is a page of its own, which is over now. On a computer it stands beside the list.
  void backIfPage() {
    if (!wide) back<void>();
  }
}
