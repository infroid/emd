import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// A computer that several people share. Everybody has a PIN of their own, so the log says who did what. A PIN can never sign a
/// prescription: that takes the passkey of the doctor.
class StPinScreen extends ConsumerStatefulWidget {
  const StPinScreen({super.key});

  @override
  ConsumerState<StPinScreen> createState() => _StPinScreenState();
}

class _StPinScreenState extends ConsumerState<StPinScreen> {
  static const _shares = [StaffRole.desk, StaffRole.clinicNurse, StaffRole.billing, StaffRole.pharmacy];
  final _digits = TextEditingController();
  late final _people = _whoHere();
  late StaffRole _who = _people.contains(RoleScope.of(context)) ? RoleScope.of(context) : _people.first;
  bool _wrong = false;

  /// Those whose work is in this app. Where nobody shares a screen it is the person alone.
  List<StaffRole> _whoHere() {
    final app = RoleScope.buildOf(context), role = RoleScope.of(context);
    if (app == null) return _shares;
    final here = [..._shares.where(app.roles.contains)];
    return here.length > 1 ? here : [role == StaffRole.door ? app.places.first : role];
  }

  @override
  void dispose() {
    _digits.dispose();
    super.dispose();
  }

  void _typed(String digits) {
    setState(() => _wrong = false);
    if (digits.length < 4) return;
    if (digits == '2580') return ref.read(roleProvider.notifier).go(_who);
    Buzz.failed();
    _digits.clear();
    setState(() => _wrong = true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.entryLockedScreen, leading: const BackKey()),
      children: [
        const Center(child: EmdObject(Obj.lock, size: 92)),
        const Gap(),
        EmdSlab(
          choice: true,
          label: w.entryWhoAreYou,
          children: [
            for (final role in _people)
              EmdRow(
                seatOf(role).person,
                lead: EmdAvatar(initialsOf(seatOf(role).person)),
                sub: context.roleName(role),
                picked: role == _who,
                onPressed: () => setState(() => _who = role),
              ),
          ],
        ),
        const Gap.slab(),
        EmdOtp(label: w.entryPin, length: 4, wrong: _wrong, controller: _digits, autofocus: false, onChanged: _typed),
        const Gap(),
        Words.small(_wrong ? w.entryPinWrong : w.entryPinRule, center: true, tone: _wrong ? Tone.bad : Tone.muted),
        if (usesMock) Words.small(w.entrySamplePin('2580'), center: true),
      ],
    );
  }
}
