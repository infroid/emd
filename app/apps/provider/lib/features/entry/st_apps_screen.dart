import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// Only in the preview: every app for staff, to look at with made-up people.
class StAppsScreen extends ConsumerWidget {
  const StAppsScreen({super.key});

  static const _clinic = [
        StaffRole.doctor,
        StaffRole.desk,
        StaffRole.owner,
        StaffRole.clinicNurse,
        StaffRole.pharmacy,
        StaffRole.waitingRoom,
      ],
      _hospital = [
        StaffRole.consultant,
        StaffRole.nurse,
        StaffRole.lab,
        StaffRole.pathologist,
        StaffRole.scan,
        StaffRole.billing,
        StaffRole.store,
        StaffRole.hospital,
      ],
      _above = [StaffRole.headOffice, StaffRole.console, StaffRole.patientPages];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    EmdKeys apps(List<StaffRole> roles) => EmdKeys.big([
      for (final r in roles)
        KeyItem(context.roleName(r), obj: r.obj, onPressed: () => ref.read(roleProvider.notifier).go(r)),
    ]);
    return EmdPage(
      head: EmdHead(w.entrySamples, sub: w.entrySamplesWhat, leading: const BackKey()),
      children: [
        EmdSection(w.entryClinics, first: true),
        apps(_clinic),
        EmdSection(w.entryHospitals),
        apps(_hospital),
        EmdSection(w.entryAbove),
        apps(_above),
      ],
    );
  }
}
