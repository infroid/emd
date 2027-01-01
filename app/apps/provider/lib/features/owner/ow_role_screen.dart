import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/log.dart';
import '../../shared/role.dart';
import 'rights_controller.dart';

/// What each job may do. A lock is a line that EMD has drawn: no clinic can let a desk read prescriptions.
class OwRoleScreen extends ConsumerStatefulWidget {
  const OwRoleScreen({super.key});

  @override
  ConsumerState<OwRoleScreen> createState() => _OwRoleScreenState();
}

class _OwRoleScreenState extends ConsumerState<OwRoleScreen> with Busy {
  final _changed = <(StaffRole, Right), bool>{};
  StaffRole _role = StaffRole.desk;

  Future<void> _save() async {
    final ok = await attempt(
      () => ref.read(rightsProvider.notifier).save({..._changed}),
      log: (LogKind.access, context.words.logRights(_changed.length)),
    );
    if (!ok || !mounted) return;
    setState(_changed.clear);
    context.toast(context.words.saved);
  }

  void _flip((StaffRole, Right) key, bool on, bool saved) =>
      setState(() => on == saved ? _changed.remove(key) : _changed[key] = on);

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.ownerRights,
      value: ref.watch(rightsProvider),
      retry: () => ref.invalidate(rightsProvider),
      acts: [
        Act(
          _changed.isEmpty ? w.save : w.ownerSaveChanges(_changed.length),
          EmdIcons.check2,
          _changed.isEmpty || busy ? null : _save,
          main: true,
        ),
      ],
      panes: (context, all) => [
        Pane([
          if (context.wide)
            EmdTable<Right>(
              rows: Right.values,
              columns: [
                EmdCol(w.ownerCanThey, (r) => EmdCell(w.ownerRight(r.name), strong: true), flex: 3),
                for (final role in rightRoles)
                  EmdCol(context.roleName(role), (r) => _cell(context, (role, r), all[(role, r)]!)),
              ],
              row: (r) => EmdRow(w.ownerRight(r.name)),
            )
          else ...[
            Center(child: EmdObject(_role.obj, size: 92)),
            const Gap(),
            EmdPills<StaffRole>(
              label: w.ownerJob,
              slide: true,
              options: [for (final r in rightRoles) (r, context.roleName(r))],
              chosen: {_role},
              onChanged: (r) => setState(() => _role = r),
            ),
            const Gap(),
            EmdSlab(
              children: [
                for (final r in Right.values)
                  EmdRow(w.ownerRight(r.name), end: _cell(context, (_role, r), all[(_role, r)]!)),
              ],
            ),
          ],
          const Gap(),
          EmdStateLine(w.ownerLocked, icon: EmdIcons.lock),
        ]),
      ],
    );
  }

  Widget _cell(BuildContext context, (StaffRole, Right) key, Grant g) {
    final w = context.words, on = _changed[key] ?? g.on;
    if (g.fixed) return EmdStatus(g.on ? w.ownerAlways : w.ownerNever, tone: g.on ? Tone.act : Tone.muted);
    return EmdSwitch(
      label: '${context.roleName(key.$1)}, ${w.ownerRight(key.$2.name)}',
      on: on,
      onChanged: (on) => _flip(key, on, g.on),
    );
  }
}
