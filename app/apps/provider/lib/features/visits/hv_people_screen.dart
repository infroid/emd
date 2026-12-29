import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'people_controller.dart';
import 'widgets/home_patient_sheet.dart';
import 'widgets/home_patient_view.dart';

/// Everybody a nurse on their own looks after. Who rings up directly is added here.
class HvPeopleScreen extends ConsumerStatefulWidget {
  const HvPeopleScreen({super.key});

  @override
  ConsumerState<HvPeopleScreen> createState() => _HvPeopleScreenState();
}

class _HvPeopleScreenState extends ConsumerState<HvPeopleScreen> with Picks {
  Future<void> _add() async {
    final id = await context.sheet<String>((_) => const HomePatientSheet());
    if (id != null && mounted) pick(id, 'hvPerson');
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.visitsPeople,
      root: true,
      value: ref.watch(homePeopleProvider),
      retry: () => ref.invalidate(homePeopleProvider),
      acts: [Act(w.visitsAddPatient, EmdIcons.personPlus, _add)],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.visitsNoPeople, obj: Obj.people, action: w.visitsAddPatient, onAction: _add)]),
          ];
        }
        final open = all.where((p) => p.id == picked).firstOrNull ?? all.first;
        return [
          Pane([
            EmdSlab(
              children: [
                for (final p in all)
                  EmdRow(
                    '${p.name}, ${p.age}',
                    lead: PatientFace(p.name),
                    sub: p.next == null
                        ? p.why
                        : w.visitsNextAt(context.say.date(p.next!.$1), context.say.clock(p.next!.$2)),
                    subTone: p.next == null ? Tone.muted : Tone.act,
                    picked: context.wide ? p == open : null,
                    onPressed: () => pick(p.id, 'hvPerson'),
                  ),
              ],
            ),
          ], width: 400),
          Pane([HomePatientView(open)], phone: false, foot: [PlanVisit(open)]),
        ];
      },
    );
  }
}

class HvPersonScreen extends ConsumerWidget {
  const HvPersonScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(homePeopleProvider), p = all.value?.where((p) => p.id == id).firstOrNull;
    return CarePage(
      p?.name ?? w.visitsPeople,
      sub: p == null ? null : '${p.age}, ${p.why}',
      value: all,
      retry: () => ref.invalidate(homePeopleProvider),
      panes: (context, _) => [
        if (p == null)
          Pane([EmdEmpty(w.visitsNoPeople, obj: Obj.people)])
        else
          Pane([HomePatientView(p)], foot: [PlanVisit(p)]),
      ],
    );
  }
}
