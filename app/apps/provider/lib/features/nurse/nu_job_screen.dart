import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/patient_words.dart';
import 'care_controller.dart';

/// One thing to do. For a needle the person, the allergies and the batch are asked first, and it is written down where it went in.
/// What has to be asked, and how long somebody waits afterwards: for a clinician to confirm.
class NuJobScreen extends ConsumerStatefulWidget {
  const NuJobScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<NuJobScreen> createState() => _NuJobScreenState();
}

class _NuJobScreenState extends ConsumerState<NuJobScreen> with Busy {
  static const _places = ['left', 'right', 'hip'];
  final _asked = <String>{};
  String? _place;
  late final _used = <String, int>{};

  Future<void> _finish(ClinicJob j) async {
    if (!await attempt(() => ref.read(jobsProvider.notifier).finish(j.id)) || !mounted) return;
    final w = context.words, who = context.firstNameOf(j.person);
    context
      ..toast(j.needle ? w.nurseJobGiven(who) : w.nurseJobDone(j.what))
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, j = ref.watch(jobsProvider).value?.where((j) => j.id == widget.id).firstOrNull;
    if (j == null) {
      return EmdPage(
        head: EmdHead(w.nurseToDo, leading: const BackKey()),
        children: [EmdEmpty(w.nurseNoJobs, obj: Obj.tick)],
      );
    }
    final who = context.firstNameOf(j.person),
        checks = {
          'name': w.nurseNameAsked,
          if (j.needle) 'allergy': w.nurseAllergyAsked,
          if (j.batch != null) 'batch': w.nurseBatch(j.batch!),
          if (j.withWhom != null) 'agrees': w.nurseAgrees(j.withWhom!),
        };
    final ready = _asked.containsAll(checks.keys) && (!j.needle || _place != null);
    return EmdPage(
      head: EmdHead(j.what, sub: '${j.person}, ${j.age}, ${j.token}', leading: const BackKey()),
      foot: EmdFoot(
        note: j.needle ? w.nurseWaits15(who) : w.nurseUsedWhere,
        children: [
          EmdButton(
            j.needle ? w.nurseGivenNow : w.done,
            icon: EmdIcons.checkLg,
            onPressed: busy || !ready ? null : () => _finish(j),
          ),
        ],
      ),
      children: [
        Center(child: EmdObject(j.obj, size: 92)),
        const Gap(),
        EmdSlab(
          children: [
            for (final MapEntry(:key, :value) in checks.entries)
              EmdCheck(
                value,
                on: _asked.contains(key),
                onChanged: (on) => setState(() => on ? _asked.add(key) : _asked.remove(key)),
              ),
          ],
        ),
        if (j.needle) ...[
          EmdSection(w.nurseWhere),
          EmdPills<String>(
            label: w.nurseWhere,
            options: [for (final p in _places) (p, w.nursePlace(p))],
            chosen: {?_place},
            onChanged: (p) => setState(() => _place = p),
          ),
        ],
        EmdSection(w.nurseUsed),
        EmdSlab(
          children: [
            for (final MapEntry(key: (name, obj), value: usual) in j.used.entries)
              EmdRow(
                name,
                obj: MediaQuery.sizeOf(context).width < 390 ? null : obj,
                end: EmdStepper(
                  value: _used[name] ?? usual,
                  max: 20,
                  less: w.nurseLess(name),
                  more: w.nurseMore(name),
                  onChanged: (n) => setState(() => _used[name] = n.toInt()),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
