import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/role.dart';
import '../owner_controller.dart';

/// A new seat. The person joins with a code on their own phone.
class InviteSheet extends ConsumerStatefulWidget {
  const InviteSheet({super.key});

  @override
  ConsumerState<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<InviteSheet> with Busy {
  static const _jobs = [
    StaffRole.doctor,
    StaffRole.desk,
    StaffRole.clinicNurse,
    StaffRole.pharmacy,
    StaffRole.billing,
    StaffRole.lab,
  ];
  String _name = '';
  StaffRole _job = StaffRole.desk;

  Future<void> _send() async {
    final w = context.words, name = _name.trim();
    if (!await attempt(() => ref.read(staffProvider.notifier).invite(name, _job)) || !mounted) return;
    context
      ..toast(w.ownerIsInvited(name))
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, doctor = _job == StaffRole.doctor;
    return EmdSheet(
      title: w.ownerInvite,
      foot: [EmdButton(w.ownerSendInvite, onPressed: busy || _name.trim().isEmpty ? null : _send)],
      children: [
        EmdField(w.ownerName, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _name = t)),
        const Gap(),
        EmdPills<StaffRole>(
          label: w.ownerJob,
          options: [for (final r in _jobs) (r, context.roleName(r))],
          chosen: {_job},
          onChanged: (r) => setState(() => _job = r),
        ),
        if (doctor) ...[const Gap(), EmdNote(w.ownerDoctorCheck, tone: Tone.warn)],
      ],
    );
  }
}
