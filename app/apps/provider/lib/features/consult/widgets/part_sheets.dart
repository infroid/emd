import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../consult_controller.dart';

/// A sheet that changes one part of the draft and closes when it is saved.
abstract class _PartState<T extends ConsumerStatefulWidget> extends ConsumerState<T> with Busy<T> {
  Future<void> save(ClinicVisit visit, void Function(DraftEdit d) change) async {
    if (await attempt(() => ref.changeDraft(visit.id, change)) && mounted) context.closeSheet<void>();
  }
}

/// What it is. The names on offer are what the doctor said or what the clinic has on file, never a proposal of the AI.
class DiagnosisSheet extends ConsumerStatefulWidget {
  const DiagnosisSheet(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  ConsumerState<DiagnosisSheet> createState() => _DiagnosisSheetState();
}

class _DiagnosisSheetState extends _PartState<DiagnosisSheet> {
  late final _picked = {for (final d in widget.visit.draft.diagnoses) d.name: d.suspected};
  late final _offered = {
    for (final d in [...widget.visit.offeredDiagnoses, ...widget.visit.draft.diagnoses]) d.name: d.suspected,
  };
  final _other = TextEditingController();
  bool _otherSuspected = false;

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  Future<void> _done() {
    final other = _other.text.trim();
    return save(widget.visit, (d) {
      d.diagnoses = [
        for (final MapEntry(key: name, value: suspected) in _picked.entries)
          VisitDiagnosis(name: name, suspected: suspected),
        if (other.isNotEmpty && !_picked.containsKey(other)) VisitDiagnosis(name: other, suspected: _otherSuspected),
      ];
    });
  }

  void _flip(String name) =>
      setState(() => _picked.containsKey(name) ? _picked.remove(name) : _picked[name] = _offered[name]!);

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.consultDiagnosis,
      foot: [EmdButton(w.done, onPressed: busy ? null : _done)],
      children: [
        if (_offered.isNotEmpty) ...[
          EmdSlab(
            label: w.consultDiagnosis,
            children: [
              for (final MapEntry(key: name, value: suspected) in _offered.entries)
                EmdRow(
                  name,
                  obj: Obj.stethoscope,
                  sub: suspected ? w.consultOnlySuspected : null,
                  many: true,
                  picked: _picked.containsKey(name),
                  onPressed: () => _flip(name),
                ),
            ],
          ),
          const Gap(),
        ],
        EmdField(w.consultAnotherDiagnosis, controller: _other, onChanged: (_) => setState(() {})),
        if (_other.text.trim().isNotEmpty)
          EmdRow(
            w.consultOnlySuspected,
            end: EmdSwitch(
              label: w.consultOnlySuspected,
              on: _otherSuspected,
              onChanged: (on) => setState(() => _otherSuspected = on),
            ),
          ),
      ],
    );
  }
}

class AdviceSheet extends ConsumerStatefulWidget {
  const AdviceSheet(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  ConsumerState<AdviceSheet> createState() => _AdviceSheetState();
}

class _AdviceSheetState extends _PartState<AdviceSheet> {
  late final _advice = TextEditingController(text: widget.visit.draft.advice);

  @override
  void dispose() {
    _advice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.consultAdvice,
      foot: [
        EmdButton(
          w.done,
          onPressed: busy
              ? null
              : () => save(widget.visit, (d) => d.advice = _advice.text.trim().isEmpty ? null : _advice.text.trim()),
        ),
      ],
      children: [EmdField(w.consultWhatToDo, controller: _advice, lines: 3)],
    );
  }
}

class NextVisitSheet extends ConsumerStatefulWidget {
  const NextVisitSheet(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  ConsumerState<NextVisitSheet> createState() => _NextVisitSheetState();
}

class _NextVisitSheetState extends _PartState<NextVisitSheet> {
  late int? _days = widget.visit.draft.nextVisitInDays;
  late bool _remind = widget.visit.draft.remindPatient;

  Future<void> _done() => save(
    widget.visit,
    (d) => d
      ..nextVisitInDays = _days
      ..remindPatient = _remind,
  );
  void _choose(int? days) => setState(() => _days = days);

  @override
  Widget build(BuildContext context) {
    final w = context.words, day = _days == null ? null : context.say.now.indiaDay.add(_days!);
    final options = [
      for (final n in {null, 7, 14, 30, widget.visit.draft.nextVisitInDays})
        (n, n == null ? w.consultNone : w.forDays(n)),
    ];
    return EmdSheet(
      title: w.consultNextVisit,
      foot: [EmdButton(w.done, onPressed: busy ? null : _done)],
      children: [
        if (options.length > 4)
          EmdPills(label: w.consultNextVisit, options: options, chosen: {_days}, onChanged: _choose)
        else
          EmdSeg(label: w.consultNextVisit, options: options, chosen: _days, onChanged: _choose),
        if (day != null) ...[
          const Gap(),
          EmdRow(
            w.consultRemindPatient,
            lead: EmdLeaf(day: '${day.day}', month: context.say.month(day.month)),
            sub: w.consultAround(context.say.date(day, weekday: true)),
            end: EmdSwitch(label: w.consultRemindPatient, on: _remind, onChanged: (on) => setState(() => _remind = on)),
          ),
        ],
      ],
    );
  }
}
