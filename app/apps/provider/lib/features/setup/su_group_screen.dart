import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// Several branches begin with the name that stands above them. Head office opens the branches one by one.
class SuGroupScreen extends ConsumerStatefulWidget {
  const SuGroupScreen({super.key});

  @override
  ConsumerState<SuGroupScreen> createState() => _SuGroupScreenState();
}

class _SuGroupScreenState extends ConsumerState<SuGroupScreen> {
  String _name = '';

  /// The pretend server has one group, and this one becomes it.
  void _open() {
    if (usesMock) ref.read(roleProvider.notifier).go(StaffRole.headOffice);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.setupGroup, leading: const BackKey()),
      foot: EmdFoot(children: [EmdButton(w.setupGroupOpen, onPressed: _name.trim().isEmpty ? null : _open)]),
      children: [
        const Center(child: EmdObject(Obj.pin, size: 92)),
        const Gap(),
        EmdField(w.setupGroupName, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _name = t)),
      ],
    );
  }
}
