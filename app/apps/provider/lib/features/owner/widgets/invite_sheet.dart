import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/money_book.dart';
import '../../../shared/role.dart';
import '../staff_controller.dart';

/// A new seat. The person joins with a code on their own phone.
class InviteSheet extends ConsumerStatefulWidget {
  const InviteSheet(this.firm, {super.key});
  final Firm firm;

  @override
  ConsumerState<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends ConsumerState<InviteSheet> with Busy {
  String _name = '', _phone = '';
  bool get _ready => _name.trim().isNotEmpty && _phone.replaceAll(RegExp(r'\D'), '').length >= 10;
  StaffRole _job = StaffRole.desk;

  Future<void> _send() async {
    final w = context.words, name = _name.trim();
    final ok = await attempt(() => ref.read(staffProvider(widget.firm).notifier).invite(name, _job, _phone.trim()));
    if (!ok || !mounted) return;
    context
      ..toast(w.ownerIsInvited(name))
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, doctor = _job == StaffRole.doctor;
    return EmdSheet(
      title: w.ownerInvite,
      foot: [EmdButton(w.ownerSendInvite, onPressed: busy || !_ready ? null : _send)],
      children: [
        EmdField(w.ownerName, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _name = t)),
        const Gap(),
        EmdField(
          w.ownerPhone,
          hint: '90000 00000',
          keyboard: TextInputType.phone,
          onChanged: (t) => setState(() => _phone = t),
        ),
        const Gap(),
        EmdPills<StaffRole>(
          label: w.ownerJob,
          options: [for (final r in jobsAt(widget.firm)) (r, context.roleName(r))],
          chosen: {_job},
          onChanged: (r) => setState(() => _job = r),
        ),
        if (doctor) ...[const Gap(), EmdNote(w.ownerDoctorCheck, tone: Tone.warn)],
      ],
    );
  }
}
