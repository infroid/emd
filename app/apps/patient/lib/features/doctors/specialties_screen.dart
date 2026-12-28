import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';

/// What hurts? All specialities by their everyday word, the most booked first.
class SpecialtiesScreen extends ConsumerStatefulWidget {
  const SpecialtiesScreen({super.key});

  @override
  ConsumerState<SpecialtiesScreen> createState() => _SpecialtiesScreenState();
}

class _SpecialtiesScreenState extends ConsumerState<SpecialtiesScreen> {
  final _field = TextEditingController();
  String get _asked => _field.text.trim().toLowerCase();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.doctorsSpecialities, leading: const BackKey()),
      children: [
        AsyncView(
          ref.watch(specialitiesProvider),
          rows: 5,
          onRetry: () => ref.invalidate(specialitiesProvider),
          builder: (_, all) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdSearch(w.doctorsSearchSpecialities(all.length), controller: _field, onChanged: (_) => setState(() {})),
              if (_asked.isEmpty)
                _All(all)
              else ...[
                const Gap.group(),
                _Shelf(all.where((s) => s.fits(context, _asked)).toList(), named: true),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

extension _InWords on Speciality {
  /// "Heart". One the app does not know yet has only its medical name.
  String short(BuildContext context) =>
      context.words.specialityShort(id) == id ? name : context.words.specialityShort(id);

  /// By any word for it: the everyday ones, the medical one, and what the server adds in English, such as "bp".
  bool fits(BuildContext context, String asked) {
    final w = context.words;
    final all = [name, w.speciality(id), w.specialityShort(id), w.specialityPlain(id), ...searchWords];
    return all.any((word) => word.toLowerCase().contains(asked));
  }
}

class _All extends StatelessWidget {
  const _All(this.all);
  final List<Speciality> all;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final others = all.skip(6).toList()..sort((a, b) => a.short(context).compareTo(b.short(context)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.doctorsMostBooked),
        _Shelf(all.take(6).toList()),
        EmdSection(w.doctorsOthers),
        _Shelf(others),
        EmdSection(w.doctorsNotDoctor),
        EmdSlab(
          children: [
            EmdRow(w.doctorsEmergency, obj: Obj.ambulance, danger: true, onPressed: () => context.start('sos')),
            EmdRow(w.speciality('pharmacy'), obj: Obj.shop, onPressed: () => context.open('pharmacy')),
          ],
        ),
      ],
    );
  }
}

/// Specialities side by side. With [named] the medical name stands under the everyday word, if it is another one.
class _Shelf extends StatelessWidget {
  const _Shelf(this.list, {this.named = false});
  final List<Speciality> list;
  final bool named;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    if (list.isEmpty) {
      return EmdEmpty(
        w.doctorsNoSpeciality,
        icon: EmdIcons.search,
        words: w.doctorsNoSpecialityWhy,
        action: w.doctorsSearchAll,
        onAction: () => context.open('search', {'scope': SearchKind.doctor.name}),
      );
    }
    return EmdKeys.big([for (final s in list) _key(context, s)]);
  }

  KeyItem _key(BuildContext context, Speciality s) {
    final short = s.short(context), medical = context.words.speciality(s.id);
    return KeyItem(
      short,
      obj: specialityObj(s.id),
      sub: named && medical != short ? medical : null,
      say: {short, context.words.specialityPlain(s.id), medical}.join(', '),
      onPressed: () => context.open('specialtyDocs', {'id': s.id}),
    );
  }
}
