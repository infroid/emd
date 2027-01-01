import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../../../shared/order_state.dart';
import '../pharmacy_controller.dart';

/// How a product, a pharmacy and an order are written.
extension PharmacyWords on BuildContext {
  /// "5 mg/5 mL, pack of 60".
  String packOf(Product p) => [?p.strength, words.pharmacyPackOf(p.packSize)].join(', ');

  /// "9 ml left". Only the number when the pack was never recorded.
  String leftOf(OnShelf m) {
    final left = m.stock.left, unit = m.medicine.pack?.unit;
    if (left == null) return words.pharmacyNotCounted;
    if (left == 0) return words.pharmacyNoneLeft;
    return words.pharmacyLeft(unit == null ? say.number(left) : amount(MedicineQuantity(amount: left, unit: unit)));
  }

  /// "7 days left" where that is certain, "9 ml left" everywhere else.
  String lastsFor(OnShelf m) {
    final days = m.days;
    return days == null || days == 0 ? leftOf(m) : words.pharmacyDaysLeft(days);
  }

  String kilometres(int metres) => words.pharmacyKm(say.number(metres / 1000, decimals: 1));

  /// "Today, 6:00 PM to 8:00 PM", or "Today, in about 45 min" for one that comes as soon as it is packed.
  String slotOf(DeliverySlot slot) => slot.from == null
      ? words.pharmacySoon(say.day(slot.to), shortSpan(slot.to.difference(say.now)))
      : words.pharmacyWindow(say.day(slot.to), say.time(slot.from!), say.time(slot.to));

  /// "today, 6:00 PM" inside a sentence. A weekday keeps its capital.
  String inside(String said, DateTime at) => at.indiaDay.since(say.now.indiaDay).abs() > 1 ? said : lowerFirst(said);

  /// "45 min", "1.5 h".
  String shortSpan(Duration time) {
    final (number, unit) = timeParts(time);
    return '$number $unit';
  }

  (String, String) timeParts(Duration time) {
    final minutes = time.inMinutes < 1 ? 1 : time.inMinutes;
    return minutes < 60
        ? ('$minutes', words.pharmacyUnit('min'))
        : (say.number(minutes / 60, decimals: 1), words.pharmacyUnit('h'));
  }

  String orderState(Order o) => words.pharmacyState(o.status.name);

  /// "1:40 PM" today, with the day on any other.
  String timeOf(DateTime at) => at.indiaDay == say.now.indiaDay ? say.time(at) : inside(say.dayTime(at), at);

  /// The names of the medicines in it.
  String namesIn(Order o) => o.lines.map((l) => l.product.name).join(', ');

  /// When it comes, came, or can be collected.
  String orderWhen(Order o) {
    final w = words, last = o.steps.last.at, at = o.expectedAt, slot = o.slot;
    return switch (o.status) {
      OrderStatus.delivered || OrderStatus.collected => last == null ? orderState(o) : say.dayTime(last),
      OrderStatus.cancelled || OrderStatus.awaitingPayment => orderState(o),
      OrderStatus.readyToCollect => w.pharmacyAtCounter,
      OrderStatus.outForDelivery when at != null => w.pharmacyExpected(timeOf(at)),
      _ when slot?.from != null => w.pharmacyPlannedFor(inside(slotOf(slot!), slot.to)),
      _ when at != null => o.pickup ? w.pharmacyReadyAround(timeOf(at)) : w.pharmacyExpected(timeOf(at)),
      _ => orderState(o),
    };
  }

  String placeOf(DeliveryAddress address) => words.pharmacyPlace(address.kind.name);
}

String lowerFirst(String words) => words[0].toLowerCase() + words.substring(1);

/// "10:12" where there is no room for AM and PM.
(String, String) splitTime(String time) {
  final at = time.lastIndexOf(RegExp(r'\s'));
  return at < 0 ? (time, '') : (time.substring(0, at), time.substring(at + 1));
}

extension ProductPicture on Product {
  Obj get obj {
    final own = MedicineForm.values.where((f) => f.value == form).firstOrNull;
    return own == null ? Obj.pillbottle : medicineObj(own);
  }
}

extension ShelfPicture on OnShelf {
  RingPart get tone => switch (stock.left) {
    null => RingPart.todo,
    0 => RingPart.late,
    _ => low ? RingPart.watch : RingPart.done,
  };
}

extension PlacePicture on DeliveryAddress {
  Obj get obj => kind == DeliveryAddressKind.home ? Obj.home : Obj.pin;
}

/// The part of the day it comes in, or the scooter for one that starts at once.
extension SlotPicture on DeliverySlot {
  Obj get obj => from == null ? Obj.scooter : DayPart.of(from!.minuteOfDay).obj;
}

extension OrderPicture on Order {
  Obj get obj => status == OrderStatus.outForDelivery ? Obj.scooter : Obj.bag;
}
