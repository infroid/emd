import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// What a ward asks the store for.
typedef StoreAsk = ({String id, String ward, String who, String at, bool urgent, List<(String, int)> lines, bool sent});

final asksProvider = AsyncNotifierProvider<AsksKeeper, List<StoreAsk>>(AsksKeeper.new);

class AsksKeeper extends SampleDesk<List<StoreAsk>> {
  @override
  List<StoreAsk> filled() => const [
    (
      id: 'a1',
      ward: 'ICU',
      who: 'Anil Thomas',
      at: '12:55 PM',
      urgent: true,
      lines: [('Cannula 20G', 10), ('IV set, adult', 12), ('Gloves, nitrile M', 4)],
      sent: false,
    ),
    (
      id: 'a2',
      ward: 'Ward 3',
      who: 'Reshma Pawar',
      at: '12:05 PM',
      urgent: false,
      lines: [('Gauze roll', 6), ('Syringe 5 ml', 100)],
      sent: false,
    ),
    (
      id: 'a3',
      ward: 'Theatre',
      who: 'Joel Mathew',
      at: '10:20 AM',
      urgent: false,
      lines: [('Suture 3-0', 8)],
      sent: true,
    ),
  ];
  @override
  List<StoreAsk> empty() => const [];

  Future<void> send(String id) => change(
    (all) => all.withOne(
      (a) => a.id == id,
      (a) => (id: a.id, ward: a.ward, who: a.who, at: a.at, urgent: a.urgent, lines: a.lines, sent: true),
    ),
  );
}
