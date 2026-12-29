import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/prescription_words.dart';
import '../consult_controller.dart';
import '../usual.dart';

/// The usual prescriptions of this doctor. One is opened, looked at with its doses, and taken over line by line. What comes in passes the
/// same checks as a typed line: allergy, the same medicine twice, a missing amount.
class UsualSheet extends ConsumerStatefulWidget {
  const UsualSheet(this.visitId, {super.key});
  final String visitId;

  @override
  ConsumerState<UsualSheet> createState() => _UsualSheetState();
}

class _UsualSheetState extends ConsumerState<UsualSheet> with Busy {
  Usual? _open;
  final _out = <PrescribedMedicine>{};
  bool _keeping = false;
  String _name = '';

  Future<void> _take(Usual usual) async {
    final lines = [...usual.medicines.where((m) => !_out.contains(m))];
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => lines.forEach(d.add))) || !mounted) return;
    context
      ..toast(context.words.consultUsualAdded(lines.length))
      ..closeSheet<void>();
  }

  Future<void> _keep(ClinicVisit visit) async {
    final usual = Usual(_name.trim(), [for (final m in visit.draft.medicines) m.medicine]);
    if (!await attempt(() => ref.read(usualProvider.notifier).keep(usual)) || !mounted) return;
    context.toast(context.words.consultUsualKept(usual.name));
    setState(() => _keeping = false);
  }

  Future<void> _drop(Usual usual) async {
    if (!await attempt(() => ref.read(usualProvider.notifier).drop(usual.name)) || !mounted) return;
    setState(() => _open = null);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, visit = ref.watch(clinicVisitProvider(widget.visitId)).value;
    final all = ref.watch(usualProvider).value;
    if (visit == null || all == null) return EmdSheet(title: w.consultUsual, children: [EmdWait(w.consultUsual)]);
    if (_open case final usual?) return _one(context, usual, child: visit.isChild);
    if (_keeping) {
      return EmdSheet(
        title: w.consultUsualKeep,
        foot: [EmdButton(w.save, onPressed: busy || _name.trim().isEmpty ? null : () => _keep(visit))],
        children: [
          EmdField(
            w.consultUsualName,
            hint: w.consultUsualHint,
            capitals: TextCapitalization.sentences,
            onChanged: (t) => setState(() => _name = t),
          ),
        ],
      );
    }
    return EmdSheet(
      title: w.consultUsual,
      foot: [
        if (visit.draft.medicines.isNotEmpty)
          EmdButton.secondary(w.consultUsualKeep, onPressed: () => setState(() => _keeping = true)),
      ],
      children: [
        if (all.isEmpty)
          EmdEmpty(w.consultUsualNone, obj: Obj.pillbottle)
        else
          EmdSlab(
            children: [
              for (final u in all)
                EmdRow(
                  u.name,
                  obj: u.medicines.first.obj,
                  sub: u.medicines.map((m) => m.name).join(', '),
                  onPressed: () => setState(() {
                    _open = u;
                    _out.clear();
                  }),
                ),
            ],
          ),
      ],
    );
  }

  /// Kept for grown-ups. The dose of a child goes by weight, so it is typed each time. For a clinician to confirm.
  Widget _one(BuildContext context, Usual usual, {required bool child}) {
    final w = context.words, n = usual.medicines.length - _out.length;
    return EmdSheet(
      title: usual.name,
      foot: [
        EmdButton(w.consultUsualAdd(n), onPressed: busy || child || n == 0 ? null : () => _take(usual)),
        EmdButtons([
          EmdButton.quiet(w.back, onPressed: () => setState(() => _open = null)),
          EmdButton.quiet(w.consultUsualDrop, red: true, onPressed: busy ? null : () => _drop(usual)),
        ]),
      ],
      children: [
        if (child) ...[EmdNote(w.consultUsualChild, tone: Tone.warn), const Gap()],
        EmdSlab(
          label: usual.name,
          children: [
            for (final m in usual.medicines)
              EmdRow(
                m.fullName,
                obj: m.obj,
                sub: [context.doseOf(m), ?context.lengthOf(m)?.toLowerCase()].join(', '),
                many: true,
                picked: !_out.contains(m),
                onPressed: () => setState(() => _out.contains(m) ? _out.remove(m) : _out.add(m)),
              ),
          ],
        ),
      ],
    );
  }
}
