import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/plans.dart';
import '../../shared/vitals.dart';

/// What happens until the next visit: the targets of this doctor, and the question of the clinic. The app proposes no number.
class DxPlanScreen extends ConsumerStatefulWidget {
  const DxPlanScreen({super.key, required this.id});

  /// The visit.
  final String id;

  @override
  ConsumerState<DxPlanScreen> createState() => _DxPlanScreenState();
}

const _tracked = [Vital.sugar, Vital.upper, Vital.lower, Vital.weight];

class _DxPlanScreenState extends ConsumerState<DxPlanScreen> with Busy {
  Map<Vital, int>? _targets;
  int? _askOn;
  bool _touched = false, _daily = false;

  void _fill(FollowPlan p) {
    if (_touched) return;
    _targets = {...p.targets};
    _askOn = p.askOn;
    _daily = p.daily;
  }

  void _set(VoidCallback change) => setState(() {
    _touched = true;
    change();
  });

  Future<void> _save() async {
    final plan = FollowPlan(targets: _targets!, askOn: _askOn, daily: _daily);
    if (!await attempt(() => ref.read(plansProvider.notifier).save(widget.id, plan)) || !mounted) return;
    context
      ..toast(context.words.saved)
      ..back<void>();
  }

  Future<void> _target(Vital v) async {
    final typed = await context.sheet<int>((_) => _TargetSheet(v, _targets![v]));
    if (typed == null || !mounted) return;
    _set(() => typed == 0 ? _targets!.remove(v) : _targets![v] = typed);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, visit = ref.watch(clinicVisitProvider(widget.id)).value;
    final who = context.firstNameOf(visit?.name);
    return CarePage(
      w.consultPlan,
      sub: visit?.name,
      value: ref.watch(plansProvider),
      retry: () => ref.invalidate(plansProvider),
      panes: (context, all) {
        _fill(all[widget.id] ?? const FollowPlan());
        final asks = _askOn != null;
        return [
          Pane([
            EmdSection(w.consultTargets, first: true),
            EmdSlab(
              children: [
                for (final v in _tracked)
                  EmdRow(
                    context.vitalName(v),
                    obj: v.obj,
                    value: _targets![v] == null ? w.consultSet : w.consultUnder('${_targets![v]}'),
                    unit: _targets![v] == null ? null : v.unit,
                    onPressed: () => _target(v),
                  ),
              ],
            ),
            const Gap.s(),
            Words.small(w.consultNoTarget),
          ]),
          Pane(
            [
              EmdSection(w.consultWeAsk(who), first: context.wide),
              EmdSlab(
                children: [
                  EmdRow(
                    w.consultHowAreYou,
                    obj: Obj.chat,
                    sub: asks ? w.dayNumber(_askOn!) : w.consultNotAsked,
                    end: EmdSwitch(
                      label: w.consultHowAreYou,
                      on: asks,
                      onChanged: (on) => _set(() => _askOn = on ? 3 : null),
                    ),
                  ),
                  EmdRow(
                    w.consultDaily,
                    obj: Obj.report,
                    end: EmdSwitch(label: w.consultDaily, on: _daily, onChanged: (on) => _set(() => _daily = on)),
                  ),
                ],
              ),
              if (asks) ...[
                const Gap(),
                EmdSeg(
                  label: w.consultWhichDay,
                  options: [
                    for (final d in const [1, 3, 5, 7]) (d, w.dayNumber(d)),
                  ],
                  chosen: _askOn!,
                  onChanged: (d) => _set(() => _askOn = d),
                ),
              ],
            ],
            foot: [EmdButton(w.save, onPressed: busy ? null : _save)],
          ),
        ];
      },
    );
  }
}

/// One number, typed by the doctor. It answers with 0 for no target.
class _TargetSheet extends StatefulWidget {
  const _TargetSheet(this.v, this.before);
  final Vital v;
  final int? before;

  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  late String _typed = widget.before == null ? '' : '${widget.before}';
  bool _tried = false;

  void _save() {
    final n = int.tryParse(_typed);
    if (n == null || widget.v.slip(n.toDouble())) return setState(() => _tried = true);
    context.closeSheet(n);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: context.vitalName(widget.v),
      foot: [
        EmdButton(w.save, onPressed: _save),
        if (widget.before != null) EmdButton.quiet(w.lineRemove, onPressed: () => context.closeSheet(0)),
      ],
      children: [
        EmdField(
          w.consultUnderUnit(widget.v.unit),
          start: _typed,
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          error: _tried ? w.vitalSlip : null,
          onChanged: (t) => setState(() {
            _typed = t;
            _tried = false;
          }),
        ),
      ],
    );
  }
}
