import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/role.dart';
import '../../shared/vitals.dart';
import '../../shared/ward.dart';
import 'care_controller.dart';
import 'widgets/bed_view.dart';

/// Writes down the vitals of a bed or of somebody in the queue. For the queue the fields are the ones the doctor asked for. A value
/// outside the range turns red while it is typed. On a ward saving it calls the doctor, in the clinic a dangerous one does.
class NuVitalsScreen extends ConsumerStatefulWidget {
  const NuVitalsScreen({super.key, required this.id, this.name, this.age});

  /// A bed such as 307, a token such as A12, or a visit at home.
  final String id;

  /// Given for a visit at home. Then the page answers whether a value is out of range, and the visit calls the doctor.
  final String? name;
  final int? age;

  @override
  ConsumerState<NuVitalsScreen> createState() => _NuVitalsScreenState();
}

class _NuVitalsScreenState extends ConsumerState<NuVitalsScreen> with Busy {
  static const _ward = [Vital.oxygen, Vital.pulse, Vital.breaths, Vital.heat, Vital.upper, Vital.lower];
  final _typed = <Vital, double>{};

  bool get _isBed => int.tryParse(widget.id) != null;
  bool get _atHome => widget.name != null;

  bool _red(int? age) => _typed.entries.any((e) => e.key.red(e.value, age));

  Future<void> _save(int? age) async {
    final w = context.words, off = _red(age), alarm = _typed.entries.any((e) => e.key.alarm(e.value, age));
    final done = await attempt(() async {
      await ref.read(vitalsProvider.notifier).save(widget.id, {..._typed}, by: seatOf(RoleScope.of(context)).person);
      // with an alarm the patient is not done before the doctor was told
      if (!_isBed && !_atHome && !alarm) await ref.read(waitingProvider.notifier).finish(widget.id);
      if (_isBed) await _tellTheBoard(age);
    });
    if (!done || !mounted) return;
    context.toast(w.nurseVitalsSaved);
    // a dangerous value never leaves the nurse alone with it
    if (alarm && !_isBed && !_atHome) return context.swap('nuHigh', {'id': widget.id});
    context.back<bool>(off);
    if (off && _isBed) await context.sheet<void>((_) => CallDoctorSheet(widget.id));
  }

  /// The list of the ward shows what was measured last and when, not the number from before.
  Future<void> _tellTheBoard(int? age) async {
    final now = ref.read(vitalsProvider).requireValue[widget.id]!, ward = ref.read(wardProvider);
    final bed = ward.value?.where((b) => b.no == widget.id).firstOrNull;
    if (bed == null || !mounted) return;
    final off = context.vitalsSaid(now, (v, value) => v.red(value, age)), whole = _ward.every(now.fresh.containsKey);
    final (what, at) = off.firstOrNull ?? context.vitalsSaid(now, (v, _) => _typed.containsKey(v)).first;
    final news = off.isEmpty && whole
        ? context.words.nurseSteadyAt(context.say.time(now.at!))
        : [what, if (at != null) context.say.time(at)].join(', ');
    final state = off.isNotEmpty ? PlaceState.bad : (bed.state == PlaceState.bad ? PlaceState.taken : bed.state);
    await ref.read(wardProvider.notifier).set(widget.id, state, news);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final bed = ref.watch(wardProvider).value?.where((b) => b.no == widget.id).firstOrNull;
    final inQueue = ref.watch(waitingProvider).value?.where((p) => p.token == widget.id).firstOrNull;
    final last = ref.watch(vitalsProvider).value?[widget.id], asked = inQueue?.asks ?? _ward;
    final age = inQueue?.age ?? bed?.age ?? widget.age,
        grown = grownUp(age),
        off = _red(age),
        slip = _typed.entries.any((e) => e.key.slip(e.value));
    final bmi = grown ? Measured({...?last?.values, ..._typed}).bmi : null;
    void typed(Vital v, double? n) => setState(() => n == null ? _typed.remove(v) : _typed[v] = n);
    Widget fields(List<Vital> vitals) =>
        VitalFields(vitals, last: last, typed: _typed, onTyped: typed, grownUp: grown, age: age);
    return EmdPage(
      head: EmdHead(
        inQueue == null ? w.nurseVitals : '${inQueue.name}, ${inQueue.age}',
        sub: inQueue == null ? widget.name ?? bed?.name ?? widget.id : '${inQueue.token}, ${context.asked(asked)}',
        leading: const BackKey(),
      ),
      foot: _typed.isEmpty
          ? null
          : EmdFoot(
              children: [
                if (off && (_isBed || _atHome))
                  EmdButton.danger(w.nurseSaveAndCall, onPressed: busy || slip ? null : () => _save(age))
                else
                  EmdButton(w.save, onPressed: busy || slip ? null : () => _save(age)),
              ],
            ),
      children: [
        Center(child: EmdObject(asked.first.obj, size: 92)),
        const Gap(),
        fields(asked),
        const Gap(),
        if (inQueue != null) ...[
          EmdMore(
            w.nurseMeasureMore,
            icon: EmdIcons.plus,
            children: [
              fields([
                for (final v in Vital.values)
                  if (!asked.contains(v)) v,
              ]),
            ],
          ),
          const Gap(),
        ],
        if (bmi != null && _typed.containsKey(Vital.weight)) ...[
          Words(w.nurseBmi(context.say.number(bmi, decimals: 1)), center: true),
          const Gap(),
        ],
        Words.small(w.nurseLastTime, center: true),
      ],
    );
  }
}
