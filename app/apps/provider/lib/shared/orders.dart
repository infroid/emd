import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'patient_words.dart';
import 'sample_desk.dart';

enum OrderKind {
  medicine(Obj.tablet),
  drip(Obj.iv),
  test(Obj.lab),
  care(Obj.care);

  const OrderKind(this.obj);
  final Obj obj;
}

/// Written, on, held for now, or stopped for good.
enum OrderState { unsigned, on, held, stopped }

/// How a medicine gets into the body.
enum OrderWay { mouth, drip, injection, nebuliser, skin }

/// Something the ward does because a doctor has signed it. The medicines and doses of the samples are for a clinician to confirm.
@immutable
class WardOrder {
  const WardOrder(
    this.id,
    this.bed,
    this.kind,
    this.what, {
    this.dose = '',
    this.way,
    this.perDay,
    this.whenNeeded = '',
    this.how = '',
    this.days,
    required this.by,
    required this.at,
    this.state = OrderState.on,
    this.why = '',
    this.byPhone = false,
  });
  final String id, bed, what, dose;
  final OrderKind kind;
  final OrderWay? way;

  /// How often in a day. Null: once, or only when needed.
  final int? perDay;

  /// "Pain". Empty: at fixed times.
  final String whenNeeded;

  /// In words, for a test or for care.
  final String how;

  /// Null: until a doctor stops it.
  final int? days;
  final String by;
  final DateTime at;
  final OrderState state;

  /// Why it is held or stopped, or given in spite of an allergy.
  final String why;

  /// Said on the phone and read back by a nurse. A doctor signs it later.
  final bool byPhone;

  bool get isMedicine => kind == OrderKind.medicine || kind == OrderKind.drip;
  bool get runs => state == OrderState.on || (state == OrderState.unsigned && byPhone);

  WardOrder copyWith({String? bed, OrderState? state, String? why, String? dose, String? by, DateTime? at}) =>
      WardOrder(
        id,
        bed ?? this.bed,
        kind,
        what,
        dose: dose ?? this.dose,
        way: way,
        perDay: perDay,
        whenNeeded: whenNeeded,
        how: how,
        days: days,
        by: by ?? this.by,
        at: at ?? this.at,
        state: state ?? this.state,
        why: why ?? this.why,
        byPhone: byPhone,
      );
}

final wardOrdersProvider = AsyncNotifierProvider<OrdersKeeper, List<WardOrder>>(OrdersKeeper.new);

class OrdersKeeper extends SampleDesk<List<WardOrder>> {
  static const _nair = 'Dr. Meera Nair';

  @override
  List<WardOrder> filled() {
    final before = DateTime.utc(2026, 6, 10, 4, 30), today = DateTime.utc(2026, 6, 12, 3, 40);
    return [
      WardOrder(
        'o1',
        '307',
        OrderKind.medicine,
        'Ceftriaxone',
        dose: '1 g',
        way: OrderWay.drip,
        perDay: 1,
        days: 5,
        by: _nair,
        at: before,
      ),
      WardOrder(
        'o2',
        '307',
        OrderKind.medicine,
        'Azithromycin',
        dose: '500 mg',
        way: OrderWay.mouth,
        perDay: 1,
        days: 3,
        by: _nair,
        at: before,
      ),
      WardOrder(
        'o3',
        '307',
        OrderKind.medicine,
        'Salbutamol',
        dose: '2.5 mg',
        way: OrderWay.nebuliser,
        perDay: 4,
        by: _nair,
        at: before,
      ),
      WardOrder(
        'o4',
        '307',
        OrderKind.medicine,
        'Paracetamol',
        dose: '650 mg',
        way: OrderWay.mouth,
        whenNeeded: 'Fever',
        by: _nair,
        at: before,
      ),
      WardOrder(
        'o5',
        '307',
        OrderKind.drip,
        'Normal saline',
        dose: '75 ml/h',
        way: OrderWay.drip,
        by: _nair,
        at: today,
      ),
      WardOrder('o6', '307', OrderKind.care, 'Oxygen', how: '2 litres, nose tube', by: _nair, at: today),
      WardOrder('o7', '307', OrderKind.test, 'Sputum sample', how: 'Today', by: _nair, at: today),
      WardOrder(
        'o8',
        '307',
        OrderKind.medicine,
        'Amlodipine',
        dose: '5 mg',
        way: OrderWay.mouth,
        perDay: 1,
        by: _nair,
        at: today,
        state: OrderState.held,
        why: 'BP was low',
      ),
      WardOrder('o9', '310', OrderKind.care, 'Nothing by mouth', how: 'Since 6 AM', by: _nair, at: today),
      WardOrder(
        'o10',
        '318',
        OrderKind.medicine,
        'Paracetamol',
        dose: '650 mg',
        way: OrderWay.mouth,
        perDay: 3,
        by: _nair,
        at: before,
      ),
      WardOrder('o11', '324', OrderKind.care, 'Dressing', how: 'Every morning', by: _nair, at: before),
      WardOrder(
        'o12',
        '306',
        OrderKind.medicine,
        'Ondansetron',
        dose: '4 mg',
        way: OrderWay.drip,
        whenNeeded: 'Vomiting',
        by: 'Dr. Arjun Kulkarni',
        at: before,
      ),
    ];
  }

  @override
  List<WardOrder> empty() => const [];

  Future<void> add(WardOrder order) => change((all) => [...all, order]);

  /// Holds, stops, starts again or changes the dose. The old line stays in the log with who and when.
  Future<void> set(String id, WardOrder Function(WardOrder now) next) =>
      change((all) => all.withOne((o) => o.id == id, next));

  /// The doctor signs all that waits at a bed, also what was said on the phone.
  Future<void> sign(String bed, String by) => change(
    (all) => [
      for (final o in all)
        o.bed == bed && o.state == OrderState.unsigned ? o.copyWith(state: OrderState.on, by: by) : o,
    ],
  );
}

extension OrderWords on BuildContext {
  /// "By mouth, 3 times a day, for 5 days".
  String orderHow(WardOrder o) => [
    if (o.way != null) words.orderWay(o.way!.name),
    if (o.whenNeeded.isNotEmpty)
      words.orderNeeded(o.whenNeeded)
    else if (o.perDay != null)
      words.orderPerDay(o.perDay!),
    if (o.how.isNotEmpty) o.how,
    if (o.days != null) words.forDays(o.days!),
  ].join(', ');

  /// Who ordered it and when. A held or stopped one says why.
  String orderBy(WardOrder o) => switch (o.state) {
    OrderState.held => words.orderHeld(o.why),
    OrderState.stopped => words.orderStopped(o.why),
    _ => '${shortName(o.by)}, ${say.dayTime(o.at)}',
  };
}

/// One order, as the doctor and the nurse see it.
class OrderRow extends StatelessWidget {
  const OrderRow(this.o, {super.key, this.onPressed});
  final WardOrder o;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final w = context.words, off = o.state == OrderState.held || o.state == OrderState.stopped;
    return EmdRow(
      [o.what, if (o.dose.isNotEmpty) o.dose].join(' '),
      obj: o.kind.obj,
      sub: '${context.orderHow(o)}\n${context.orderBy(o)}',
      subTone: off ? Tone.warn : Tone.muted,
      end: o.state == OrderState.unsigned
          ? EmdStatus(o.byPhone ? w.orderByPhone : w.orderNotSigned, tone: Tone.warn)
          : null,
      onPressed: onPressed,
    );
  }
}
