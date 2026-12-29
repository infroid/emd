import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'licences_controller.dart';
import 'widgets/licence_sheet.dart';

/// Which paper ends next?
class MgLicencesScreen extends ConsumerStatefulWidget {
  const MgLicencesScreen({super.key});

  @override
  ConsumerState<MgLicencesScreen> createState() => _MgLicencesScreenState();
}

class _MgLicencesScreenState extends ConsumerState<MgLicencesScreen> with Busy {
  Future<void> _open(Licence l) async {
    final w = context.words, today = context.say.now.indiaDay, keep = ref.read(licencesProvider.notifier);
    final what = await context.askOne(
      l.name,
      [if (!l.asked) 'asked', 'new'],
      say: (a) => a == 'new' ? w.hospitalNewPaper : w.hospitalPaperAsked,
      sub: (a) => a == 'new' ? null : l.no,
    );
    if (what == null || !mounted) return;
    if (what == 'asked') {
      await attempt(() => keep.asked(l.name));
      return;
    }
    final ends = await context.askDay(
      w.hospitalEnds,
      start: today.add(365),
      first: today.add(1),
      last: today.add(3650),
    );
    if (ends != null && mounted) await attempt(() => keep.renewed(l.name, ends));
  }

  String _until(Licence l) {
    final day = context.say.date(l.ends, year: true);
    return l.paper == null ? day : context.words.hospitalWithPaper(day);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, today = context.say.now.indiaDay;
    return CarePage(
      w.hospitalLicences,
      value: ref.watch(licencesProvider),
      retry: () => ref.invalidate(licencesProvider),
      acts: [Act(w.hospitalAddPaper, EmdIcons.plusLg, () => context.sheet<void>((_) => const LicenceSheet()))],
      panes: (context, all) => [
        Pane([
          if (all.isEmpty)
            EmdEmpty(w.hospitalNoPapers, obj: Obj.licence)
          else
            EmdSlab(
              children: [
                for (final l in all)
                  EmdRow(
                    l.name,
                    obj: l.obj,
                    sub: l.asked ? w.hospitalPaperAsked : _until(l),
                    subTone: l.asked ? Tone.act : Tone.muted,
                    value: l.left(today) <= 90 ? '${l.left(today)}' : null,
                    unit: l.left(today) <= 90 ? w.hospitalDays : null,
                    valueTone: l.asked
                        ? Tone.plain
                        : l.left(today) < 30
                        ? Tone.bad
                        : Tone.warn,
                    opens: true,
                    onPressed: busy ? null : () => _open(l),
                  ),
              ],
            ),
          const Gap(),
          Words.small(w.hospitalPapersRemind, center: true),
        ]),
      ],
    );
  }
}
