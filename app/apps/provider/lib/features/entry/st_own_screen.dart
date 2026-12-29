import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'own_controller.dart';

/// Name, number and email, to correct. The registration of a doctor was checked, so only EMD changes it.
class StOwnScreen extends ConsumerStatefulWidget {
  const StOwnScreen({super.key});

  @override
  ConsumerState<StOwnScreen> createState() => _StOwnScreenState();
}

class _StOwnScreenState extends ConsumerState<StOwnScreen> with Busy {
  String? _name, _phone, _email;
  bool _tried = false;

  Future<void> _save(StaffRole role, OwnDetails now) async {
    setState(() => _tried = true);
    if (!_named(now.name) || !_reachable(now.phone) || !_mail(now.email)) return;
    if (!await attempt(() => ref.read(ownDetailsProvider.notifier).save(role, now)) || !mounted) return;
    context
      ..toast(context.words.saved)
      ..back<void>();
  }

  static bool _named(String t) => t.trim().isNotEmpty;
  static bool _reachable(String t) => t.replaceAll(RegExp(r'\D'), '').length >= 10;
  static bool _mail(String t) => RegExp(r'^\S+@\S+\.\S+$').hasMatch(t.trim());

  @override
  Widget build(BuildContext context) {
    final w = context.words, role = RoleScope.of(context);
    return CarePage(
      w.entryOwn,
      value: ref.watch(ownDetailsProvider),
      retry: () => ref.invalidate(ownDetailsProvider),
      panes: (context, all) {
        final before = all[role] ?? OwnDetails(seatOf(role).person, '', '');
        final now = OwnDetails(_name ?? before.name, _phone ?? before.phone, _email ?? before.email);
        return [
          Pane(
            [
              EmdWho(initials: initialsOf(before.name), pic: pictureOf(before.name), name: before.name, small: true),
              const Gap.slab(),
              EmdField(
                w.entryName,
                start: before.name,
                capitals: TextCapitalization.words,
                error: _tried && !_named(now.name) ? w.entryNameNeeded : null,
                onChanged: (t) => setState(() => _name = t),
              ),
              const Gap(),
              EmdField(
                w.entryPhone,
                start: before.phone,
                help: w.entryPhoneWho,
                keyboard: TextInputType.phone,
                error: _tried && !_reachable(now.phone) ? w.entryPhoneNeeded : null,
                onChanged: (t) => setState(() => _phone = t),
              ),
              const Gap(),
              EmdField(
                w.entryEmailName,
                start: before.email,
                keyboard: TextInputType.emailAddress,
                error: _tried && !_mail(now.email) ? w.entryEmailNeeded : null,
                onChanged: (t) => setState(() => _email = t),
              ),
              if (before.name.startsWith('Dr. ')) ...[
                const Gap(),
                EmdField(w.entryRegistration, start: 'MMC-2011/XXXX', readOnly: true, help: w.entryRegistrationHow),
              ],
            ],
            foot: [EmdButton(w.save, onPressed: busy ? null : () => _save(role, now))],
          ),
        ];
      },
    );
  }
}
