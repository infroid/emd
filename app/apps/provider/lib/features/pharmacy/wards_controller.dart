import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';
import 'register_controller.dart';
import 'stock_controller.dart';

/// What a ward asks for: by bed, or for its cupboard.
@immutable
class WardAsk {
  const WardAsk(
    this.id,
    this.ward,
    this.who,
    this.at,
    this.lines, {
    required this.doctor,
    this.urgent = false,
    this.sent = false,
  });

  /// [who] wrote it down, [doctor] has ordered it.
  final String id, ward, who, doctor, at;
  final bool urgent, sent;
  final List<(String name, int count)> lines;
}

final wardAsksProvider = AsyncNotifierProvider<WardAsksKeeper, List<WardAsk>>(WardAsksKeeper.new);

class WardAsksKeeper extends SampleDesk<List<WardAsk>> {
  static const _meera = 'Dr. Meera Nair';

  @override
  List<WardAsk> filled() => const [
    WardAsk(
      'w1',
      'Bed 307',
      'Reshma Pawar',
      '12:58 PM',
      [('Salbutamol nebules', 6), ('Azithromycin 500 mg', 3)],
      doctor: _meera,
      urgent: true,
    ),
    WardAsk('w2', 'ICU', 'Anil Thomas', '12:40 PM', [
      ('Noradrenaline', 10),
      ('Midazolam', 5),
      ('Saline 500 ml', 24),
    ], doctor: _meera),
    WardAsk('w3', 'Ward A', 'Rita Dsouza', '11:15 AM', [('Paracetamol 650 mg', 60)], doctor: _meera, sent: true),
  ];
  @override
  List<WardAsk> empty() => const [];

  /// [packed] goes up, batch by batch for each medicine. It leaves the shelf and is written into the register like at the counter. What
  /// was not there stays open. For a lawyer to confirm: whether a ward of the same house counts as a supply for the H1 register.
  Future<void> send(WardAsk ask, Map<String, Map<String, int>> packed) async {
    int of(String name) => packed[name]?.values.fold<int>(0, (a, b) => a + b) ?? 0;
    final stock = await ref.read(stockProvider.future);
    final left = [
      for (final (name, n) in ask.lines)
        if (n > of(name)) (name, n - of(name)),
    ];
    await change(
      (all) => all.withOne(
        (a) => a.id == ask.id,
        (a) => WardAsk(
          a.id,
          a.ward,
          a.who,
          a.at,
          left.isEmpty ? a.lines : left,
          doctor: a.doctor,
          urgent: a.urgent,
          sent: left.isEmpty,
        ),
      ),
    );
    for (final MapEntry(key: name, value: from) in packed.entries) {
      await ref.read(stockProvider.notifier).use(name, from);
    }
    await ref.read(registerProvider.future);
    await ref.read(registerProvider.notifier).write([
      for (final (name, _) in ask.lines)
        if (of(name) > 0 && stock.any((s) => s.name == name && s.h1))
          (patient: ask.ward, medicine: name, count: of(name), doctor: ask.doctor, address: houseAddress),
    ]);
  }
}
