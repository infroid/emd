import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/records.dart';
import '../../shared/reports.dart';
import 'widgets/add_patient_sheet.dart';
import 'widgets/record_view.dart';
import 'widgets/start_visit.dart';

enum _Show { all, back }

/// All patients of the doctor, and who should have come back.
class DxPatientsScreen extends ConsumerStatefulWidget {
  const DxPatientsScreen({super.key});

  @override
  ConsumerState<DxPatientsScreen> createState() => _DxPatientsScreenState();
}

class _DxPatientsScreenState extends ConsumerState<DxPatientsScreen> with Picks {
  _Show _show = _Show.all;
  String _search = '';

  Future<void> _add() async {
    final id = await context.sheet<String>((_) => const AddPatientSheet());
    if (id == null || !mounted) return;
    context.toast(context.words.saved);
    pick(id, 'dxPatient');
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, reports = ref.watch(reportsProvider).value?.where((r) => r.open).length ?? 0;
    return CarePage(
      w.patientsTitle,
      root: true,
      value: ref.watch(recordsProvider),
      retry: ref.reloadRecords,
      acts: [
        Act(
          reports == 0 ? w.patientsReports : w.patientsReportsNew(reports),
          EmdIcons.fileEarmarkMedical,
          () => context.open('dxReports'),
        ),
        Act(w.patientsAdd, EmdIcons.personPlus, _add),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([
              EmdEmpty(
                w.patientsNone,
                obj: Obj.people,
                words: w.patientsNoneWhat,
                action: w.patientsAdd,
                onAction: _add,
              ),
            ]),
          ];
        }
        final shown = [
          for (final p in all)
            if ((_show == _Show.all || p.lateBack) && p.answersTo(_search)) p,
        ];
        // who was seen today is done: they stay out of the way until somebody looks for them
        final today = context.say.now.indiaDay, folds = _show == _Show.all && _search.trim().isEmpty;
        final seen = [
          for (final p in shown)
            if (folds && p.last == today) p,
        ];
        final open = all.where((p) => p.id == picked).firstOrNull ?? shown.firstOrNull ?? all.first;
        return [
          Pane([
            EmdSearch(w.patientsSearch, onChanged: (t) => setState(() => _search = t)),
            const Gap(),
            EmdSeg(
              label: w.patientsShow,
              options: [
                (_Show.all, w.patientsAll),
                (_Show.back, w.patientsLateBack(all.where((p) => p.lateBack).length)),
              ],
              chosen: _show,
              onChanged: (s) => setState(() => _show = s),
            ),
            const Gap(),
            if (shown.isEmpty)
              EmdEmpty(w.patientsNoMatch, obj: Obj.people, action: w.patientsAdd, onAction: _add)
            else if (shown.length > seen.length)
              EmdSlab(
                children: [
                  for (final p in shown)
                    if (!seen.contains(p)) _row(context, p, open),
                ],
              ),
            if (seen.isNotEmpty)
              EmdMore(
                '${w.seenToday}, ${seen.length}',
                open: shown.length == seen.length,
                children: [
                  EmdSlab(children: [for (final p in seen) _row(context, p, open)]),
                ],
              ),
          ], width: 400),
          Pane([RecordView(open)], phone: false, foot: [StartVisit(open)]),
        ];
      },
    );
  }

  Widget _row(BuildContext context, PatientRecord p, PatientRecord open) {
    final w = context.words;
    return EmdRow(
      '${p.name}, ${p.age}',
      lead: PatientFace(p.name),
      sub: p.lateBack
          ? w.patientsShouldBe(context.say.date(p.back!))
          : p.about.isEmpty
          ? (p.last == null ? w.patientsNew : w.patientsLast(context.say.date(p.last!)))
          : p.about.join(', '),
      subTone: p.lateBack ? Tone.warn : Tone.muted,
      picked: context.wide ? p.id == open.id : null,
      onPressed: () => pick(p.id, 'dxPatient'),
    );
  }
}
