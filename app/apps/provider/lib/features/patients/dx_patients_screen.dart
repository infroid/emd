import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'records_controller.dart';
import 'widgets/record_view.dart';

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

  @override
  Widget build(BuildContext context) {
    final w = context.words, reports = ref.watch(reportsProvider).value?.where((r) => !r.seen).length ?? 0;
    return CarePage(
      w.patientsTitle,
      root: true,
      value: ref.watch(recordsProvider),
      retry: () => ref.invalidate(recordsProvider),
      acts: [
        Act(
          reports == 0 ? w.patientsReports : w.patientsReportsNew(reports),
          EmdIcons.fileEarmarkMedical,
          () => context.open('dxReports'),
        ),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.patientsNone, obj: Obj.people, words: w.patientsNoneWhat)]),
          ];
        }
        final shown = [
          for (final p in all)
            if ((_show == _Show.all || p.lateBack) && p.name.toLowerCase().contains(_search.toLowerCase())) p,
        ];
        final open = all.where((p) => p.id == picked).firstOrNull ?? shown.firstOrNull ?? all.first;
        return [
          Pane([
            EmdSearch(w.patientsSearch, onChanged: (t) => setState(() => _search = t.trim())),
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
              EmdEmpty(w.patientsNoMatch, obj: Obj.people)
            else
              EmdSlab(
                children: [
                  for (final p in shown)
                    EmdRow(
                      '${p.name}, ${p.age}',
                      lead: PatientFace(p.name),
                      sub: p.lateBack
                          ? w.patientsShouldBe(p.back!)
                          : p.about.isEmpty
                          ? w.patientsLast(p.last)
                          : p.about.join(', '),
                      subTone: p.lateBack ? Tone.warn : Tone.muted,
                      picked: context.wide ? p == open : null,
                      onPressed: () => pick(p.id, 'dxPatient'),
                    ),
                ],
              ),
          ], width: 400),
          Pane([RecordView(open)], phone: false),
        ];
      },
    );
  }
}
