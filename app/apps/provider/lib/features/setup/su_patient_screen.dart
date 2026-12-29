import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/people.dart';
import '../../shared/person_fields.dart';

/// The patients of an old list, typed in one after the other. Somebody who is there already is shown, never put together with another one.
class SuPatientScreen extends ConsumerStatefulWidget {
  const SuPatientScreen({super.key});

  @override
  ConsumerState<SuPatientScreen> createState() => _SuPatientScreenState();
}

class _SuPatientScreenState extends ConsumerState<SuPatientScreen> with Busy {
  NewPerson _person = NewPerson();
  bool _tried = false;

  /// A new one gives empty fields.
  int _count = 0;

  Future<void> _save() async {
    final p = _person, said = context.words.setupPersonIn(p.name.trim());
    if (p.gaps.isNotEmpty) return setState(() => _tried = true);
    final keep = ref.read(peopleProvider.notifier);
    final ok = await attempt(
      () => keep.add(p.name.trim(), p.years!, p.sex!, p.phone.trim(), guardian: p.guardian.trim()),
    );
    if (!ok || !mounted) return;
    context.toast(said);
    setState(() {
      _person = NewPerson();
      _tried = false;
      _count++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.setupOldPatient,
      value: ref.watch(peopleProvider),
      retry: () => ref.invalidate(peopleProvider),
      panes: (context, all) {
        final same = _person.digits.length < 10 ? const <Person>[] : all.onNumber(_person.phone);
        return [
          Pane(
            [
              const Center(child: EmdObject(Obj.user, size: 72)),
              const Gap(),
              PersonFields(
                _person,
                key: ValueKey(_count),
                gaps: _tried ? _person.gaps : const {},
                onChanged: () => setState(() {}),
              ),
              if (same.isNotEmpty) ...[
                EmdSection(w.setupOnNumber),
                EmdSlab(children: [for (final p in same) EmdRow('${p.name}, ${p.age}', sub: p.phone)]),
              ],
              if (_count > 0) ...[const Gap(), Words.small(w.setupTyped(_count), center: true)],
            ],
            foot: [EmdButton(w.setupSaveNext, onPressed: busy ? null : _save)],
          ),
        ];
      },
    );
  }
}
