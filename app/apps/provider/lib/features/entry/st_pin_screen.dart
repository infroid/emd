import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// A computer that several people share. Everybody has a PIN of their own, so the log says who did what. A PIN can never sign a
/// prescription: that takes the passkey of the doctor. After "Lock this screen" there is no way back, only the PIN. From the sign-in page
/// it is a page like any other.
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

  /// Wrong tries in a row. After five of them no PIN counts for half a minute. The server has to count as well.
  static const _most = 5, _pause = 30;
  int _tries = 0, _wait = 0;
  Timer? _clock;

  /// Those whose work is in this app. Where nobody shares a screen it is the person alone.
  List<StaffRole> _whoHere() {
    final app = RoleScope.buildOf(context), role = RoleScope.of(context);
    if (app == null) return _shares;
    final here = [..._shares.where(app.roles.contains)];
    return here.length > 1 ? here : [role == StaffRole.door ? app.places.first : role];
  }

  @override
  void dispose() {
    _clock?.cancel();
    _digits.dispose();
    super.dispose();
  }

  void _typed(String digits) {
    setState(() => _wrong = false);
    if (digits.length < 4) return;
    if (digits == '2580') {
      ref.read(roleProvider.notifier).go(_who);
      return ref.read(lockedProvider.notifier).open();
    }
    Buzz.failed();
    _digits.clear();
    setState(() => _wrong = true);
    if (++_tries == _most) _rest();
  }

  void _rest() {
    _tries = 0;
    _wait = _pause;
    _clock = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _wait--);
      if (_wait == 0) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.entryLockedScreen, leading: ref.watch(lockedProvider) ? null : const BackKey()),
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
                onPressed: () => setState(() {
                  _who = role;
                  _digits.clear();
                }),
              ),
          ],
        ),
        const Gap.slab(),
        if (_wait > 0)
          Words.title(w.entryPinWait(_wait), center: true)
        else
          // a new field for each person, ready to type
          EmdOtp(
            key: ValueKey(_who),
            label: w.entryPin,
            length: 4,
            wrong: _wrong,
            controller: _digits,
            onChanged: _typed,
          ),
        const Gap(),
        if (_wrong && _wait == 0) Words.small(w.entryPinWrong, center: true, tone: Tone.bad),
        if (usesMock) Words.small(w.entrySamplePin('2580'), center: true),
      ],
    );
  }
}
