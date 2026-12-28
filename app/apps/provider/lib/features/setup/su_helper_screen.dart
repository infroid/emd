import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';
import 'setup_controller.dart';
import 'widgets/step_page.dart';

/// A helper gets a seat of their own, on their own phone. Nobody shares the login of the doctor.
class SuHelperScreen extends ConsumerStatefulWidget {
  const SuHelperScreen({super.key});

  @override
  ConsumerState<SuHelperScreen> createState() => _SuHelperScreenState();
}

class _SuHelperScreenState extends ConsumerState<SuHelperScreen> {
  StaffRole _role = StaffRole.desk;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return StepPage(
      SetupStep.helper,
      title: w.setupStep('helper'),
      ready: (d) => d.helper.trim().isNotEmpty,
      save: (saved, d) => saved.copyWith(helper: d.helper),
      button: w.done,
      children: (context, now, set) => [
        EmdField(
          w.setupHelperName,
          start: now.helper,
          capitals: TextCapitalization.words,
          onChanged: (t) => set(now.copyWith(helper: t)),
        ),
        const Gap(),
        EmdSeg(
          label: w.setupHelperJob,
          options: [
            for (final r in const [StaffRole.desk, StaffRole.clinicNurse]) (r, context.roleName(r)),
          ],
          chosen: _role,
          onChanged: (r) => setState(() => _role = r),
        ),
        const Gap.slab(),
        EmdSigns([
          SignItem(w.setupSeesQueue, obj: Obj.people),
          if (_role == StaffRole.desk)
            SignItem(w.setupTakesFee, obj: Obj.cash)
          else
            SignItem(w.setupNotesVitals, obj: Obj.cuff),
          SignItem(w.setupNeverSigns, obj: Obj.lock),
        ]),
        if (now.helper.trim().isNotEmpty) ...[
          const Gap.slab(),
          Center(child: EmdQr('https://clinic.example.com/join/K4M7', label: w.setupHelperCode(now.helper), size: 150)),
          const Gap(),
          Words.small(w.setupHelperScan(now.helper.trim().split(' ').first), center: true),
        ],
      ],
    );
  }
}
