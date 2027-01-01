import 'package:emd_data/emd_data.dart' hide VisitNote;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';
import '../../shared/visit_notes.dart';
import '../../shared/vitals.dart';

/// What is measured and found today. It goes onto the paper, and the next visit starts from it.
class DxVitalsScreen extends ConsumerStatefulWidget {
  const DxVitalsScreen({super.key, required this.id});

  /// The visit.
  final String id;

  @override
  ConsumerState<DxVitalsScreen> createState() => _DxVitalsScreenState();
}

class _DxVitalsScreenState extends ConsumerState<DxVitalsScreen> with Busy {
  /// Asked first, and the ones behind "More".
  static const _asked = [Vital.upper, Vital.lower, Vital.weight, Vital.pulse],
      _more = [Vital.oxygen, Vital.heat, Vital.sugar, Vital.height];
  final _typed = <Vital, double>{};
  String? _complaint, _found;

  Future<void> _save() async {
    final before = ref.read(visitNotesProvider).value?[widget.id] ?? const VisitNote();
    final note = VisitNote(complaint: _complaint ?? before.complaint, found: _found ?? before.found);
    final by = seatOf(RoleScope.of(context)).person;
    final done = await attempt(() async {
      if (_typed.isNotEmpty) await ref.read(vitalsProvider.notifier).save(widget.id, {..._typed}, by: by);
      if (_complaint != null || _found != null) await ref.read(visitNotesProvider.notifier).save(widget.id, note);
    });
    if (!done || !mounted) return;
    context
      ..toast(context.words.saved)
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, visit = ref.watch(clinicVisitProvider(widget.id)).value;
    final last = ref.watch(vitalsProvider).value?[widget.id], notes = ref.watch(visitNotesProvider);
    final grown = grownUp(visit?.age), slip = _typed.entries.any((e) => e.key.slip(e.value));
    return CarePage(
      w.consultToday,
      value: notes,
      retry: () => ref.invalidate(visitNotesProvider),
      panes: (context, all) => [
        Pane([
          EmdRow(
            context.patientName(visit?.name),
            lead: PatientFace(visit?.name),
            sub: context.ageAndSex(visit?.age, visit?.sex),
          ),
          const Gap(),
          VitalFields(
            _asked,
            last: last,
            typed: _typed,
            grownUp: grown,
            age: visit?.age,
            onTyped: (v, n) => setState(() => n == null ? _typed.remove(v) : _typed[v] = n),
          ),
          const Gap.s(),
          Words.small(grown ? w.consultInGrey : w.consultChildRanges),
          const Gap.s(),
          EmdMore(
            w.consultMoreValues,
            quiet: true,
            children: [
              VitalFields(
                _more,
                last: last,
                typed: _typed,
                grownUp: grown,
                age: visit?.age,
                onTyped: (v, n) => setState(() => n == null ? _typed.remove(v) : _typed[v] = n),
              ),
            ],
          ),
        ]),
        Pane(
          [
            EmdField(
              w.consultComplaint,
              start: all[widget.id]?.complaint ?? '',
              lines: 2,
              capitals: TextCapitalization.sentences,
              onChanged: (t) => _complaint = t.trim(),
            ),
            const Gap(),
            EmdField(
              w.consultFound,
              start: all[widget.id]?.found ?? '',
              hint: w.consultFoundHint,
              lines: 2,
              capitals: TextCapitalization.sentences,
              onChanged: (t) => _found = t.trim(),
            ),
          ],
          foot: [EmdButton(w.save, onPressed: busy || slip ? null : _save)],
        ),
      ],
    );
  }
}
