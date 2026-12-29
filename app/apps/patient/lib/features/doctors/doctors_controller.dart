import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/doctor_row.dart';

/// The kind of visit in an address, by its name in [VisitKind].
VisitKind? kindOf(String? name) => VisitKind.values.asNameMap()[name];

/// A search as it stands in the address of the results. Only `q`, `speciality` and `kind` are for other features.
DoctorQuery queryOf(ScreenParams p) => DoctorQuery(
  text: p['q'] ?? '',
  speciality: p['speciality'],
  kind: kindOf(p['kind']),
  freeToday: p.has('freeToday'),
  verifiedOnly: p.has('verifiedOnly'),
  maxFeePaise: int.tryParse(p['maxFee'] ?? ''),
  minYears: int.tryParse(p['minYears'] ?? ''),
  minRating: num.tryParse(p['minRating'] ?? ''),
  gender: DoctorGender.values.asNameMap()[p['gender']],
  degrees: p.list('degrees'),
  languages: p.list('languages'),
  sort: DoctorSort.values.asNameMap()[p['sort']] ?? DoctorSort.bestMatch,
);

/// The filters of a search. The text and the speciality say what is looked for, so they are none.
extension DoctorFilters on DoctorQuery {
  Map<String, String> get params => {
    if (text.isNotEmpty) 'q': text,
    'speciality': ?speciality,
    'kind': ?kind?.name,
    if (freeToday) 'freeToday': 'true',
    if (verifiedOnly) 'verifiedOnly': 'true',
    'maxFee': ?maxFeePaise?.toString(),
    'minYears': ?minYears?.toString(),
    'minRating': ?minRating?.toString(),
    'gender': ?gender?.name,
    if (degrees.isNotEmpty) 'degrees': degrees.join(','),
    if (languages.isNotEmpty) 'languages': languages.join(','),
    if (sort != DoctorSort.bestMatch) 'sort': sort.name,
  };

  /// The ones that lie folded away in the sheet.
  int get folded => [
    minYears != null,
    minRating != null,
    gender != null,
    degrees.isNotEmpty,
    languages.isNotEmpty,
  ].where((on) => on).length;
  int get active => folded + [kind != null, freeToday, verifiedOnly, maxFeePaise != null].where((on) => on).length;
  DoctorQuery get withoutFilters => DoctorQuery(text: text, speciality: speciality);

  /// The same search with some filters changed. One that can be off comes as a function: `kind: () => null`.
  DoctorQuery change({
    ValueGetter<VisitKind?>? kind,
    ValueGetter<int?>? maxFeePaise,
    ValueGetter<int?>? minYears,
    ValueGetter<num?>? minRating,
    ValueGetter<DoctorGender?>? gender,
    bool? freeToday,
    bool? verifiedOnly,
    List<String>? degrees,
    List<String>? languages,
    DoctorSort? sort,
  }) => DoctorQuery(
    text: text,
    speciality: speciality,
    kind: kind == null ? this.kind : kind(),
    maxFeePaise: maxFeePaise == null ? this.maxFeePaise : maxFeePaise(),
    minYears: minYears == null ? this.minYears : minYears(),
    minRating: minRating == null ? this.minRating : minRating(),
    gender: gender == null ? this.gender : gender(),
    freeToday: freeToday ?? this.freeToday,
    verifiedOnly: verifiedOnly ?? this.verifiedOnly,
    degrees: degrees ?? this.degrees,
    languages: languages ?? this.languages,
    sort: sort ?? this.sort,
  );
}

const _soonest = DoctorQuery(sort: DoctorSort.soonestFree);

/// The first free doctor of three specialities, and how many doctors there are.
final soonestProvider = Provider.autoDispose<AsyncValue<({List<Doctor> doctors, int all})>>(
  (ref) => ref.watch(doctorSearchProvider(_soonest)).whenData((page) {
    final first = <String, Doctor>{};
    for (final d in page.items) {
      if (d.verified && d.nextFreeAt != null) first.putIfAbsent(d.speciality, () => d);
    }
    return (doctors: first.values.take(3).toList(), all: page.total);
  }),
);

/// Asks again after it did not work.
void askSoonestAgain(WidgetRef ref) => ref.invalidate(doctorSearchProvider(_soonest));

/// A doctor who can be the main one.
typedef MainChoice = ({String id, String name, String speciality});

/// The one it is now. Null: none yet, or it could not be loaded.
final mainDoctorProvider = Provider.autoDispose<MainChoice?>((ref) {
  final d = ref.watch(personProvider).value?.mainDoctor;
  return d == null ? null : (id: d.id, name: d.name, speciality: d.speciality);
});

DoctorQuery mainQuery(String text) => DoctorQuery(text: text, verifiedOnly: true);

/// Who fits the text. Without one the main doctor of now stands first.
final mainChoicesProvider = Provider.autoDispose.family<AsyncValue<({List<MainChoice> doctors, bool more})>, String>((
  ref,
  text,
) {
  final now = text.isEmpty ? ref.watch(mainDoctorProvider) : null;
  return ref.watch(doctorSearchProvider(mainQuery(text))).whenData((page) {
    final others = [
      for (final d in page.items)
        if (d.id != now?.id) (id: d.id, name: d.name, speciality: d.speciality),
    ];
    return (doctors: [?now, ...others], more: page.next != null);
  });
});
