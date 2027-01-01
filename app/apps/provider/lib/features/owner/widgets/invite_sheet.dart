import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/invites.dart';
import '../../../shared/log.dart';
import '../../../shared/money_book.dart';
import '../../../shared/role.dart';
import '../staff_controller.dart';
import 'invite_code.dart';

/// A new seat. The person joins on their own phone with the code that stands here after it is made.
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
  Invite? _made;

  Future<void> _send() async {
    final name = _name.trim(), place = seatOf(RoleScope.of(context)).place;
    final staff = ref.read(staffProvider(widget.firm).notifier);
    await attempt(
      () async => _made = await staff.invite(name, _job, _phone.trim(), place),
      log: (LogKind.access, context.words.logInvited(name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, doctor = _job == StaffRole.doctor;
    if (_made case final made?) {
      return EmdSheet(title: made.name, sub: context.roleName(made.role), children: [InviteCode(made.code)]);
    }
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
