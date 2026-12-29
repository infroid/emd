import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/doctor_row.dart';
import '../../../shared/older.dart';

/// The doctors that were found, with the next ones on a tap.
class FoundDoctors extends StatelessWidget {
  const FoundDoctors(this.page, {super.key, required this.query, required this.onMore});
  final DoctorPage page;
  final DoctorQuery query;
  final Future<void> Function() onMore;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EmdSlab(
        children: [
          for (final d in page.items)
            FoundDoctor(
              d,
              kind: query.kind,
              sort: query.sort,
              mixed: query.speciality == null,
              short: query.speciality == null && query.text.isEmpty,
            ),
        ],
      ),
      if (page.next != null) ...[const Gap(), Older(onMore, words: context.words.doctorsMore)],
    ],
  );
}

/// One of them: the face, when, where, how much, and in which languages. A list by experience shows the years in the place of the time.
class FoundDoctor extends StatelessWidget {
  const FoundDoctor(
    this.doctor, {
    super.key,
    this.kind,
    this.sort = DoctorSort.bestMatch,
    this.mixed = false,
    this.short = false,
  });
  final Doctor doctor;

  /// The kind of visit the list was narrowed to.
  final VisitKind? kind;
  final DoctorSort sort;

  /// Doctors of several specialities stand in the list, so the row says which.
  final bool mixed;

  /// Everybody stands in the list: where and in which languages waits for a narrower search.
  final bool short;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = doctor, what = mixed ? w.specialityShort(d.speciality) : null;
    final fee = (kind == null ? null : d.feeFor(kind!)) ?? d.fees.first;
    final km = context.kmOf(d), languages = d.languages.map(w.doctorsLanguageName).join(', ');
    return DoctorRow.large(
      d.name,
      value: d.verified ? context.say.money(fee.feePaise) : null,
      fact: d.verified ? _fact(context) : w.doctorNotVerified,
      subTone: d.verified ? Tone.muted : Tone.warn,
      sub: short
          ? [?what, if (sort == DoctorSort.nearest) ?km].join(', ')
          : '${[?what, d.hospital, ?km].join(', ')}\n$languages',
      onPressed: () => context.open('docProfile', {'id': d.id, 'kind': ?kind?.name}),
    );
  }

  String _fact(BuildContext context) {
    final w = context.words, d = doctor;
    final by = switch (sort) {
      DoctorSort.mostExperience => w.doctorsYearsWork(d.yearsOfPractice),
      _ => null,
    };
    return by ?? (d.nextFreeAt == null ? w.doctorsNoTimes : context.say.dayTime(d.nextFreeAt!));
  }
}

/// "Nearest" counts from the home address, and there is none in the profile. The search goes on once it was added.
class NoHome extends StatelessWidget {
  const NoHome({super.key, required this.onAdded});
  final VoidCallback onAdded;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdEmpty(
      w.doctorsNoHome,
      obj: Obj.home,
      words: w.doctorsNoHomeWhy,
      action: w.doctorsOpenDetails,
      onAction: () async {
        await context.openFor<void>('account');
        if (context.mounted) onAdded();
      },
    );
  }
}
