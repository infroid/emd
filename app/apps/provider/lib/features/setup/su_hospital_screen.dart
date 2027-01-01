import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/new_ward_sheet.dart';
import '../../shared/role.dart';

/// A hospital begins with its name, its city and one ward. Everything else has its own page later.
class SuHospitalScreen extends ConsumerStatefulWidget {
  const SuHospitalScreen({super.key});

  @override
  ConsumerState<SuHospitalScreen> createState() => _SuHospitalScreenState();
}

class _SuHospitalScreenState extends ConsumerState<SuHospitalScreen> with Busy {
  String _name = '', _city = '';
  final _wards = <NewWard>[];

  Future<void> _add() async {
    final ward = await context.sheet<NewWard>((_) => NewWardSheet([for (final w in _wards) ...w.free]));
    if (ward != null && mounted) setState(() => _wards.add(ward));
  }

  Future<void> _open() async {
    final role = ref.read(roleProvider.notifier);
    final ok = await attempt(() async {
      for (final ward in _wards) {
        await addWard(ref, ward);
      }
    });
    // the pretend server has one hospital with patients, and this one becomes it
    if (ok && usesMock) role.go(StaffRole.hospitalOwner);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, ready = _name.trim().isNotEmpty && _city.trim().isNotEmpty && _wards.isNotEmpty;
    return EmdPage(
      head: EmdHead(w.setupHospital, leading: const BackKey()),
      foot: EmdFoot(children: [EmdButton(w.setupHospitalOpen, onPressed: busy || !ready ? null : _open)]),
      children: [
        const Center(child: EmdObject(Obj.hospital, size: 92)),
        const Gap(),
        EmdField(w.setupHospitalName, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _name = t)),
        const Gap(),
        EmdField(w.setupCity, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _city = t)),
        EmdSection(w.setupWards),
        EmdSlab(
          children: [
            for (final ward in _wards)
              EmdRow(
                ward.name,
                obj: Obj.bed,
                sub: w.wardRange(ward.beds, '${ward.first}', '${ward.last}'),
                end: EmdKey(
                  EmdIcons.xLg,
                  kind: KeyKind.flat,
                  size: EmdSpace.target,
                  label: w.setupWardOff(ward.name),
                  onPressed: () => setState(() => _wards.remove(ward)),
                ),
              ),
            EmdRow(w.wardAdd, icon: EmdIcons.plusLg, onPressed: _add),
          ],
        ),
      ],
    );
  }
}
