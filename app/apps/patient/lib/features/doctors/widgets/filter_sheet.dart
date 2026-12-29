import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../doctors_controller.dart';

/// Asks which doctors fit. Null: closed, and nothing changes.
Future<DoctorQuery?> askFilters(BuildContext context, DoctorQuery now) =>
    context.sheet<DoctorQuery>((_) => _FilterSheet(now));

/// The filters are a draft until the button takes them. The button counts who fits.
class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet(this.start);
  final DoctorQuery start;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late DoctorQuery _draft = widget.start;

  /// The draft that is being counted: a moment after the last change, so that a finger on a slider does not ask at every step.
  late DoctorQuery _counted = widget.start;
  Timer? _pause;

  void _set(DoctorQuery draft) {
    setState(() => _draft = draft);
    _pause?.cancel();
    _pause = Timer(const Duration(milliseconds: 250), () => mounted ? setState(() => _counted = _draft) : null);
  }

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, f = _draft, found = ref.watch(doctorSearchProvider(_counted));
    final count = _counted == f && !found.hasError ? found.value?.total : null;
    return EmdSheet(
      title: w.doctorsFilters,
      foot: [
        EmdButtons([
          EmdButton.quiet(w.doctorsClear, onPressed: () => _set(f.withoutFilters)),
          EmdButton(count == null ? w.doctorsShow : w.doctorsShowCount(count), onPressed: () => context.closeSheet(f)),
        ]),
      ],
      children: [
        EmdKeys([
          for (final (kind, obj) in const [
            (null, Obj.stethoscope),
            (VisitKind.video, Obj.video),
            (VisitKind.inPerson, Obj.hospital),
            (VisitKind.voice, Obj.phone),
          ])
            KeyItem(
              w.doctorsWay(kind?.name ?? 'any'),
              obj: obj,
              on: f.kind == kind,
              say: w.doctorsSayWay(w.doctorsWay(kind?.name ?? 'any')),
              onPressed: () => _set(f.change(kind: () => kind)),
            ),
        ]),
        EmdSection(w.doctorsSortBy),
        EmdPills(
          label: w.doctorsSortBy,
          options: [
            for (final by in const [
              DoctorSort.bestMatch,
              DoctorSort.nearest,
              DoctorSort.lowestFee,
              DoctorSort.topRated,
              DoctorSort.mostExperience,
            ])
              (by, w.doctorsSort(by.name)),
          ],
          chosen: {f.sort},
          onChanged: (by) => _set(f.change(sort: by)),
        ),
        const Gap.slab(),
        _Fee(f.maxFeePaise, onChanged: (fee) => _set(f.change(maxFeePaise: () => fee))),
        EmdRow(
          w.doctorsAvailableToday,
          end: EmdSwitch(
            on: f.freeToday,
            label: w.doctorsAvailableToday,
            onChanged: (on) => _set(f.change(freeToday: on)),
          ),
        ),
        EmdRow(
          w.doctorsVerifiedOnly,
          end: EmdSwitch(
            on: f.verifiedOnly,
            label: w.doctorsSayVerifiedOnly,
            onChanged: (on) => _set(f.change(verifiedOnly: on)),
          ),
        ),
        EmdMore(
          f.folded == 0 ? w.doctorsMoreFilters : w.doctorsMoreFiltersOn(f.folded),
          open: widget.start.folded > 0,
          children: [_MoreFilters(f, onChanged: _set)],
        ),
      ],
    );
  }
}

/// How much a visit may cost. The far end of the line is no limit.
class _Fee extends StatelessWidget {
  const _Fee(this.paise, {required this.onChanged});
  final int? paise;
  final ValueChanged<int?> onChanged;
  static const _most = 1500.0;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return _Slide(
      w.doctorsFee,
      value: paise == null ? _most : paise! / 100,
      min: 200,
      max: _most,
      steps: 26,
      say: (rupees) => rupees == _most ? w.doctorsAny : w.doctorsUpTo(context.say.money(rupees.round() * 100)),
      onChanged: (rupees) => onChanged(rupees == _most ? null : rupees.round() * 100),
    );
  }
}

/// Folded away: how long, how well, who, with which degree, in which language.
class _MoreFilters extends StatelessWidget {
  const _MoreFilters(this.query, {required this.onChanged});
  final DoctorQuery query;
  final ValueChanged<DoctorQuery> onChanged;

  static List<String> _flip(List<String> all, String one) =>
      all.contains(one) ? [...all.where((x) => x != one)] : [...all, one];

  @override
  Widget build(BuildContext context) {
    final w = context.words, f = query;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Slide(
          w.doctorsExperience,
          value: (f.minYears ?? 0).toDouble(),
          max: 20,
          steps: 20,
          say: (years) => years == 0 ? w.doctorsAny : w.doctorsYearsOrMore(years.round()),
          onChanged: (years) => onChanged(f.change(minYears: () => years == 0 ? null : years.round())),
        ),
        EmdSection(w.doctorsRating),
        EmdSeg<num?>(
          label: w.doctorsRating,
          options: [
            (null, w.doctorsAny),
            for (final n in const [4, 4.5, 4.8]) (n, '$n+'),
          ],
          chosen: f.minRating,
          onChanged: (n) => onChanged(f.change(minRating: () => n)),
        ),
        const Gap.slab(),
        EmdSeg<DoctorGender?>(
          label: w.doctorsSayGender,
          options: [
            for (final who in const [null, DoctorGender.female, DoctorGender.male])
              (who, w.doctorsGender(who?.name ?? 'any')),
          ],
          chosen: f.gender,
          onChanged: (who) => onChanged(f.change(gender: () => who)),
        ),
        EmdSection(w.doctorsQualification),
        EmdPills(
          label: w.doctorsQualification,
          options: [
            for (final name in const ['MD', 'MS', 'DM', 'DNB', 'MCh']) (name, name),
          ],
          chosen: f.degrees.toSet(),
          onChanged: (name) => onChanged(f.change(degrees: _flip(f.degrees, name))),
        ),
        EmdSection(w.doctorsLanguage),
        EmdPills(
          label: w.doctorsLanguage,
          options: _languages,
          chosen: f.languages.toSet(),
          onChanged: (code) => onChanged(f.change(languages: _flip(f.languages, code))),
        ),
      ],
    );
  }

  /// Each in its own letters, the same in every language of the app.
  static const _languages = [
    ('en', 'English'),
    ('hi', 'हिन्दी'),
    ('kn', 'ಕನ್ನಡ'),
    ('ta', 'தமிழ்'),
    ('te', 'తెలుగు'),
    ('gu', 'ગુજરાતી'),
  ];
}

/// A line to slide on, with its name and what it says now above it.
class _Slide extends StatelessWidget {
  const _Slide(
    this.name, {
    required this.value,
    this.min = 0,
    required this.max,
    required this.steps,
    required this.say,
    required this.onChanged,
  });
  final String name;
  final double value, min, max;
  final int steps;
  final String Function(double) say;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: SideBySide(
          start: Words(name, strong: true),
          end: Words(say(value), tone: Tone.muted),
        ),
      ),
      EmdSlider(value: value, min: min, max: max, steps: steps, label: name, say: say, onChanged: onChanged),
    ],
  );
}
