import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/person_fields.dart';
import '../records_controller.dart';

/// Somebody new. It answers with the id of the file.
class AddPatientSheet extends ConsumerStatefulWidget {
  const AddPatientSheet({super.key});

  @override
  ConsumerState<AddPatientSheet> createState() => _AddPatientSheetState();
}

class _AddPatientSheetState extends ConsumerState<AddPatientSheet> with Busy {
  final _person = NewPerson();
  bool _tried = false;

  Future<void> _add() async {
    setState(() => _tried = true);
    if (_person.gaps.isNotEmpty) return;
    if (!await attempt(() => ref.read(recordsProvider.notifier).add(_person)) || !mounted) return;
    context.closeSheet('new-${_person.digits}');
  }

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: context.words.patientsAdd,
    foot: [EmdButton(context.words.save, onPressed: busy ? null : _add)],
    children: [PersonFields(_person, gaps: _tried ? _person.gaps : const {}, onChanged: () => setState(() {}))],
  );
}
