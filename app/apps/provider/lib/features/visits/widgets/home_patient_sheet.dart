import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/person_fields.dart';
import '../people_controller.dart';

/// Somebody who rang up directly. It answers with the id of the new page.
class HomePatientSheet extends ConsumerStatefulWidget {
  const HomePatientSheet({super.key});

  @override
  ConsumerState<HomePatientSheet> createState() => _HomePatientSheetState();
}

class _HomePatientSheetState extends ConsumerState<HomePatientSheet> with Busy {
  final _person = NewPerson();
  String _why = '', _area = '', _street = '', _allergy = '';
  bool _tried = false;

  Set<String> get _gaps => {
    ..._person.gaps,
    if (_why.trim().isEmpty) 'why',
    if (_street.trim().isEmpty) 'street',
    if (_area.trim().isEmpty) 'area',
  };

  Future<void> _save() async {
    if (_gaps.isNotEmpty) return setState(() => _tried = true);
    final id = 'p${_person.digits}';
    final person = HomePatient(
      id,
      _person.name.trim(),
      _person.years!,
      phone: _person.phone.trim(),
      area: _area.trim(),
      address: '${_street.trim()}, ${_area.trim()}',
      why: _why.trim(),
      allergy: _allergy.trim().isEmpty ? null : _allergy.trim(),
      helper: _person.guardian.trim(),
    );
    if (await attempt(() => ref.read(homePeopleProvider.notifier).add(person)) && mounted) context.closeSheet(id);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, gaps = _tried ? _gaps : const <String>{};
    EmdField field(String key, String name, ValueChanged<String> set) => EmdField(
      name,
      capitals: TextCapitalization.sentences,
      error: gaps.contains(key) ? w.visitsNeeded : null,
      onChanged: (t) => setState(() => set(t)),
    );
    return EmdSheet(
      title: w.visitsAddPatient,
      foot: [EmdButton(w.save, onPressed: busy ? null : _save)],
      children: [
        PersonFields(_person, gaps: gaps, onChanged: () => setState(() {})),
        const Gap(),
        field('why', w.visitsWhy, (t) => _why = t),
        const Gap(),
        field('street', w.visitsStreet, (t) => _street = t),
        const Gap(),
        field('area', w.visitsAreaOf, (t) => _area = t),
        const Gap(),
        field('allergy', w.visitsAllergyAsk, (t) => _allergy = t),
      ],
    );
  }
}
