import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'role.dart';
import 'sample_desk.dart';

/// One bed of a ward, as the nurse, the manager and the ward's pharmacy see it.
@immutable
class WardBed {
  const WardBed(
    this.no,
    this.state, {
    this.name,
    this.age,
    this.day,
    this.why,
    this.news,
    this.allergy = '',
    this.mine = false,
    this.ward = three,
    this.from,
  });

  /// The ward of the sample, where the doctor and the nurse work.
  static const three = 'Ward 3';
  final String no, ward;
  final PlaceState state;

  /// Null: nobody lies here.
  final String? name, why;

  /// "Sulfa". Empty: none known. Null: nobody has asked yet.
  final String? allergy;

  /// Where somebody comes from who is on the way to this bed: "ER".
  final String? from;

  /// One short line: what is new, or until when.
  final String? news;
  final int? age, day;

  /// Belongs to the nurse of the sample.
  final bool mine;

  /// "Kavita J.", for a board that others can see.
  String? get short {
    final parts = name?.split(' ');
    return parts == null ? null : '${parts.first} ${parts.last[0]}.';
  }

  /// Somebody is promised this bed but does not lie in it yet.
  bool get isExpected => state == PlaceState.held && name != null;
  bool get isUsed => name != null && !isExpected;

  WardBed copyWith({PlaceState? state, String? news}) => WardBed(
    no,
    state ?? this.state,
    name: name,
    age: age,
    day: day,
    why: why,
    news: news ?? this.news,
    allergy: allergy,
    mine: mine,
    ward: ward,
    from: from,
  );

  /// The same person in another state, or in another bed.
  WardBed holding({String? no, String? ward, PlaceState? state, int? day, String? news, String? allergy, bool? mine}) =>
      WardBed(
        no ?? this.no,
        state ?? this.state,
        name: name,
        age: age,
        day: day ?? this.day,
        why: why,
        news: news,
        allergy: allergy ?? this.allergy,
        mine: mine ?? this.mine,
        ward: ward ?? this.ward,
      );
}

/// The allergy as the parts for allergies know it.
PatientAllergies allergiesOf(String? allergy) => PatientAllergies(
  status: switch (allergy) {
    null => AllergyStatus.notAsked,
    '' => AllergyStatus.noneKnown,
    _ => AllergyStatus.known,
  },
  names: [
    for (final a in allergy?.split(',') ?? const <String>[])
      if (a.trim().isNotEmpty) a.trim(),
  ],
);

/// The beds of the ward where the doctor and the nurse of the sample work.
final myWardProvider = Provider<AsyncValue<List<WardBed>>>(
  (ref) => ref
      .watch(wardProvider)
      .whenData(
        (all) => [
          for (final b in all)
            if (b.ward == WardBed.three) b,
        ],
      ),
);

final wardProvider = AsyncNotifierProvider<WardKeeper, List<WardBed>>(WardKeeper.new);

class WardKeeper extends SampleDesk<List<WardBed>> {
  static const _t = PlaceState.taken, _go = PlaceState.leaving;
  static const _names = {
    '301': ('Deepa Sawant', 44, 2),
    '303': ('Mohan Kale', 57, 1),
    '314': ('Sara Fernandes', 31, 1),
    '315': ('Vinod Hegde', 63, 5),
    '319': ('Hema Dixit', 49, 2),
    '320': ('Salim Qazi', 55, 3),
    '321': ('Radha Naik', 60, 1),
    '322': ('Tarun Vaidya', 38, 2),
    '323': ('Anita More', 47, 2),
    '324': ('Bharat Lokhande', 66, 8),
  };

  @override
  List<WardBed> filled() => [
    ...const [
      WardBed('302', PlaceState.free, news: 'Oxygen'),
      WardBed('304', _go, name: 'Rekha Patil', age: 52, day: 4, news: '2:00 PM'),
      WardBed('305', PlaceState.cleaning, news: '12 min'),
      WardBed(
        '306',
        _t,
        name: 'Javed Ansari',
        age: 35,
        day: 4,
        why: 'Stomach infection',
        news: 'Two doses held',
        mine: true,
      ),
      WardBed(
        '307',
        PlaceState.bad,
        name: 'Kavita Joshi',
        age: 61,
        day: 3,
        why: 'Chest infection',
        news: 'Oxygen 91%',
        allergy: 'Sulfa',
        mine: true,
      ),
      WardBed('308', _t, name: 'Nisha Thomas', age: 40, day: 2, why: 'Dengue', news: 'Platelets up', mine: true),
      WardBed('309', _go, name: 'Ganesh Bhosale', age: 50, day: 3, why: 'Fever', news: 'Home at 3:00 PM', mine: true),
      WardBed('310', _t, name: 'Lata Mane', age: 47, day: 1, why: 'Gall bladder', news: 'Theatre 2:30 PM', mine: true),
      WardBed('311', _t, name: 'Prakash Rane', age: 58, day: 3, why: 'Asthma', news: 'Steady', mine: true),
      WardBed('312', PlaceState.cleaning, news: '47 min, late'),
      WardBed(
        '313',
        PlaceState.held,
        name: 'Farida Shaikh',
        age: 62,
        why: 'Chest pain, to watch',
        news: 'New at 3:30 PM',
        allergy: null,
        mine: true,
        from: 'Front desk',
      ),
      WardBed('316', PlaceState.free, news: 'Oxygen, window'),
      WardBed('317', _go, name: 'Usha Gore', age: 64, day: 6, news: '4:00 PM'),
      WardBed('318', _go, name: 'Arun Tambe', age: 58, day: 5, news: 'Waits for insurer'),
    ],
    for (final MapEntry(key: no, value: (name, age, day)) in _names.entries)
      WardBed(no, _t, name: name, age: age, day: day),
    ..._others,
  ]..sort((a, b) => a.no.compareTo(b.no));

  /// The other wards, made from their numbers: they fit the page of the whole hospital.
  static const _wards = [
    ('General', 101, 32, 25, 4, 1, 2),
    ('Maternity', 201, 10, 7, 2, 0, 1),
    ('ICU', 401, 8, 7, 1, 0, 0),
    ('Emergency', 1, 6, 5, 0, 1, 0),
  ];
  static const _first = ['Asmita', 'Imran', 'Shalini', 'Deepak', 'Rukhsana', 'Vijay', 'Lina', 'Harish'];
  static const _last = ['Pawar', 'Khan', 'Dsouza', 'Kadam', 'Iyer'];

  static List<WardBed> get _others => [
    for (final (ward, start, beds, taken, free, cleaning, _) in _wards)
      for (var i = 0; i < beds; i++)
        if (i < taken)
          WardBed(
            '${start + i}',
            _t,
            name: '${_first[i % 8]} ${_last[(i + start) % 5]}',
            age: 24 + (i * 7 + start) % 50,
            day: 1 + i % 6,
            ward: ward,
          )
        else
          WardBed(
            '${start + i}',
            i < taken + free
                ? PlaceState.free
                : i < taken + free + cleaning
                ? PlaceState.cleaning
                : PlaceState.held,
            ward: ward,
          ),
  ];

  @override
  List<WardBed> empty() => const [];

  /// New beds, in the order of their numbers.
  Future<void> add(List<WardBed> beds) => change((all) => [...all, ...beds]..sort((a, b) => a.no.compareTo(b.no)));

  Future<void> set(String no, PlaceState state, String news) =>
      change((all) => all.withOne((b) => b.no == no, (b) => b.copyWith(state: state, news: news)));

  /// Keeps a free bed for somebody. The nurse of the ward takes them in when they are there.
  Future<void> give(String no, {required String name, required int age, required String why, String? from}) => change(
    (all) => all.withOne(
      (b) => b.no == no,
      (b) => WardBed(
        no,
        PlaceState.held,
        name: name,
        age: age,
        why: why,
        news: from,
        allergy: null,
        mine: b.ward == WardBed.three,
        ward: b.ward,
        from: from,
      ),
    ),
  );

  /// Whoever was expected lies in the bed now.
  Future<void> takeIn(String no, {required String? allergy}) => change(
    (all) => all.withOne(
      (b) => b.no == no,
      (b) => WardBed(
        no,
        PlaceState.taken,
        name: b.name,
        age: b.age,
        why: b.why,
        day: 1,
        allergy: allergy,
        mine: b.mine,
        ward: b.ward,
      ),
    ),
  );

  Future<void> allergies(String no, PatientAllergies now) => change(
    (all) => all.withOne(
      (b) => b.no == no,
      (b) => WardBed(
        no,
        b.state,
        name: b.name,
        age: b.age,
        day: b.day,
        why: b.why,
        news: b.news,
        allergy: now.status == AllergyStatus.notAsked ? null : now.names.join(', '),
        mine: b.mine,
        ward: b.ward,
        from: b.from,
      ),
    ),
  );

  /// To another bed. The old one has to be cleaned.
  Future<void> move(String from, String to) => change((all) {
    final who = all.firstWhere((b) => b.no == from), bed = all.firstWhere((b) => b.no == to);
    return [
      for (final b in all)
        if (b.no == from)
          WardBed(from, PlaceState.cleaning, ward: b.ward)
        else if (b.no == to)
          who.holding(no: to, ward: bed.ward, state: who.state, news: who.news, mine: who.mine && bed.ward == who.ward)
        else
          b,
    ];
  });

  /// The bed is empty and has to be cleaned.
  Future<void> left(String no) =>
      change((all) => all.withOne((b) => b.no == no, (b) => WardBed(no, PlaceState.cleaning, ward: b.ward)));
}

/// All beds of a ward at one look.
class WardBoard extends StatelessWidget {
  const WardBoard(this.beds, {super.key, required this.onOpen, this.open});
  final List<WardBed> beds;
  final ValueChanged<WardBed> onOpen;
  final String? open;

  @override
  Widget build(BuildContext context) {
    final w = context.words, noNames = RoleScope.of(context).seesNumbersOnly;
    String? name(WardBed b) => noNames ? null : b.short;
    String? news(WardBed b) => noNames && b.state != PlaceState.free ? null : b.news;
    return EmdPlaces(
      [
        for (final b in beds)
          EmdPlace(
            b.no,
            sub: [?name(b), news(b) ?? (b.day == null ? w.bedState(b.state.name) : w.dayNumber(b.day!))].join('\n'),
            state: b.state,
            on: b.no == open,
            say: [b.no, w.bedState(b.state.name), ?name(b), ?news(b)].join(', '),
          ),
      ],
      wide: context.wide,
      onOpen: (i) => onOpen(beds[i]),
    );
  }
}
