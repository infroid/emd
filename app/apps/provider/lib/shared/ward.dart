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
    this.allergy,
    this.mine = false,
  });
  final String no;
  final PlaceState state;

  /// Null: nobody lies here.
  final String? name, why, allergy;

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
  );
}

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
      WardBed('313', PlaceState.held, news: 'New at 3:30 PM'),
      WardBed('316', PlaceState.free, news: 'Oxygen, window'),
      WardBed('317', _go, name: 'Usha Gore', age: 64, day: 6, news: '4:00 PM'),
      WardBed('318', _go, name: 'Arun Tambe', age: 58, day: 5, news: 'Waits for insurer'),
    ],
    for (final MapEntry(key: no, value: (name, age, day)) in _names.entries)
      WardBed(no, _t, name: name, age: age, day: day),
  ]..sort((a, b) => a.no.compareTo(b.no));

  @override
  List<WardBed> empty() => const [];

  Future<void> set(String no, PlaceState state, String news) =>
      change((all) => all.withOne((b) => b.no == no, (b) => b.copyWith(state: state, news: news)));

  /// Somebody is brought into a free bed.
  Future<void> give(String no, String name) =>
      change((all) => all.withOne((b) => b.no == no, (b) => WardBed(no, PlaceState.held, news: name)));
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
