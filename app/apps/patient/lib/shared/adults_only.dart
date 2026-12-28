import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// Stands around every screen that tracks: `AdultsOnly(child: TrackScreen())`. While the date of birth is not known it asks for it, once.
/// Under 18 it says that tracking is for adults.
///
/// For a lawyer to confirm: the age, and that a child still has records and medicines.
class AdultsOnly extends ConsumerWidget {
  const AdultsOnly({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(isAdultProvider)) {
    AsyncData(value: true) => child,
    AsyncData(value: null) => const _AskBirthday(),
    AsyncData(value: false) => const _ForAdults(),
    final value => EmdPage(
      head: EmdHead(context.words.adultsTitle, leading: const BackKey()),
      children: [AsyncView(value, onRetry: () => ref.invalidate(personProvider), builder: (_, _) => const SizedBox())],
    ),
  };
}

class _ForAdults extends StatelessWidget {
  const _ForAdults();

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdPage(
      head: EmdHead(w.adultsTitle, leading: const BackKey()),
      children: [
        EmdMoment(w.adultsOnly, obj: Obj.shield, words: w.adultsStay),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(w.adultsRecords, obj: Obj.records, onPressed: () => context.open('ehr')),
            EmdRow(w.adultsMedicines, obj: Obj.pillbottle, onPressed: () => context.open('rx')),
          ],
        ),
      ],
    );
  }
}

class _AskBirthday extends ConsumerStatefulWidget {
  const _AskBirthday();

  @override
  ConsumerState<_AskBirthday> createState() => _AskBirthdayState();
}

class _AskBirthdayState extends ConsumerState<_AskBirthday> {
  Day? _born;
  var _busy = false;

  Future<void> _pick() async {
    final today = context.say.now.indiaDay;
    final day = await context.askDay(
      context.words.adultsBorn,
      start: _born ?? Day(today.year - 40),
      first: Day(today.year - 120),
      last: today,
    );
    if (mounted && day != null) setState(() => _born = day);
  }

  /// Saving replaces all details, so it sends the others as they are.
  Future<void> _save(Day born) async {
    setState(() => _busy = true);
    try {
      final p = await ref.read(personProvider.future);
      await ref
          .read(personRepository)
          .save(
            PersonRequest(
              name: p.name,
              phone: p.phone,
              email: p.email,
              birthDate: born,
              sex: p.sex,
              address: p.address,
            ),
          );
      await ref.read(personProvider.future);
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, born = _born;
    return EmdPage(
      head: EmdHead(w.adultsTitle, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          if (_busy)
            EmdWait(FrameWords.of(context).loading)
          else
            EmdButton(w.logSave, onPressed: born == null ? null : () => _save(born)),
        ],
      ),
      children: [
        EmdMoment(w.adultsWhen, obj: Obj.calendar, words: w.adultsOnly, small: true),
        const Gap.slab(),
        EmdPicker(
          w.adultsBorn,
          value: born == null ? null : context.say.date(born, year: true),
          hint: w.adultsChoose,
          icon: EmdIcons.calendar,
          onPressed: _busy ? null : _pick,
        ),
        const Gap.slab(),
        EmdNote(w.adultsOnPhone, icon: EmdIcons.phone),
      ],
    );
  }
}
