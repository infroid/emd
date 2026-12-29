import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/ward.dart';
import 'care_controller.dart';
import 'widgets/bed_view.dart';

/// Writes down the vitals of a bed or of somebody in the queue. A value outside the lines of the ward turns red while it is typed, and
/// saving it calls the doctor. A value that cannot be is asked about, never corrected.
class NuVitalsScreen extends ConsumerStatefulWidget {
  const NuVitalsScreen({super.key, required this.id, this.name});

  /// A bed such as 307, a token such as A12, or a visit at home.
  final String id;

  /// Given for a visit at home. Then the page answers whether a value is out of range, and the visit calls the doctor.
  final String? name;

  @override
  ConsumerState<NuVitalsScreen> createState() => _NuVitalsScreenState();
}

class _NuVitalsScreenState extends ConsumerState<NuVitalsScreen> with Busy {
  final _typed = <Vital, double>{};

  bool _slip(Vital v) => _typed[v] != null && (_typed[v]! < v.least || _typed[v]! > (v == Vital.heat ? 44 : 260));
  bool get _off => _typed.entries.any((e) => e.key.off(e.value));
  bool get _isBed => int.tryParse(widget.id) != null;
  bool get _atHome => widget.name != null;

  Future<void> _save() async {
    final w = context.words, off = _off;
    final done = await attempt(() async {
      if (!_isBed && !_atHome) await ref.read(waitingProvider.notifier).finish(widget.id);
      final keep = ref.read(vitalsProvider.notifier);
      keep.save(widget.id, {...keep.of(widget.id), ..._typed});
    });
    if (!done || !mounted) return;
    context
      ..toast(w.nurseVitalsSaved)
      ..back<bool>(off);
    if (off && _isBed) await context.sheet<void>((_) => CallDoctorSheet(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final bed = ref.watch(wardProvider).value?.where((b) => b.no == widget.id).firstOrNull;
    final inQueue = ref.watch(waitingProvider).value?.where((p) => p.token == widget.id).firstOrNull;
    final slip = Vital.values.any(_slip);
    return EmdPage(
      head: EmdHead(
        w.nurseVitals,
        sub: widget.name ?? bed?.name ?? inQueue?.name ?? widget.id,
        leading: const BackKey(),
      ),
      foot: _typed.isEmpty
          ? null
          : EmdFoot(
              children: [
                if (_off && (_isBed || _atHome))
                  EmdButton.danger(w.nurseSaveAndCall, onPressed: busy || slip ? null : _save)
                else
                  EmdButton(w.save, onPressed: busy || slip ? null : _save),
              ],
            ),
      children: [
        for (final line in const [
          [Vital.oxygen],
          [Vital.pulse],
          [Vital.breaths],
          [Vital.heat],
          [Vital.upper, Vital.lower],
        ]) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              Padding(padding: const EdgeInsets.only(top: 22), child: EmdObject(line.first.obj, size: 46)),
              for (final v in line) Expanded(child: _field(context, v)),
            ],
          ),
          const Gap(),
        ],
        Words.small(w.nurseLastTime, center: true),
      ],
    );
  }

  Widget _field(BuildContext context, Vital v) {
    final w = context.words, typed = _typed[v];
    return EmdField(
      [w.nurseVital(v.name), if (v.unit.isNotEmpty && v != Vital.lower) v.unit].join(', '),
      hint: context.say.number(ref.read(vitalsProvider.notifier).of(widget.id)[v]!, decimals: 1),
      keyboard: const TextInputType.numberWithOptions(decimal: true),
      error: _slip(v)
          ? w.nurseSlip
          : typed != null && v.off(typed)
          ? (_atHome ? w.nursePastUsual : w.nursePastLine)
          : null,
      onChanged: (t) => setState(() {
        final n = double.tryParse(t.replaceAll(',', '.'));
        n == null ? _typed.remove(v) : _typed[v] = n;
      }),
    );
  }
}
