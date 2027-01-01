import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/comer.dart';
import '../../../shared/records.dart';

/// Somebody new, or somebody who turns out to be on file. It answers with the id of the file.
class AddPatientSheet extends ConsumerStatefulWidget {
  const AddPatientSheet({super.key});

  @override
  ConsumerState<AddPatientSheet> createState() => _AddPatientSheetState();
}

class _AddPatientSheetState extends ConsumerState<AddPatientSheet> with Busy {
  final _who = Comer();
  bool _tried = false;

  Future<void> _add() async {
    setState(() => _tried = true);
    if (!_who.ready(ref.read(recordsProvider).value ?? const [])) return _who.showQuestion();
    late String id;
    if (!await attempt(() async => id = (await _who.file(ref)).id) || !mounted) return;
    context.closeSheet(id);
  }

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: context.words.patientsAdd,
    foot: [EmdButton(context.words.save, onPressed: busy ? null : _add)],
    children: [ComerFields(_who, tried: _tried, onChanged: () => setState(() {}))],
  );
}
