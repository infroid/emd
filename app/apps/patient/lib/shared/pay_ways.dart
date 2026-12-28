import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// How the ways to pay are called, and the question which one it is. The same for an order and for a visit.
extension PayWays on BuildContext {
  String payWay(PaymentMethod way) => words.payWay(way.name);

  /// Under the name: what it takes to pay like that.
  String payWayHow(PaymentMethod way) => words.payWayHow(way.name);

  /// The [ways] as rows in a sheet. Null: closed without an answer.
  Future<PaymentMethod?> askPayWay(List<PaymentMethod> ways, {PaymentMethod? chosen}) => sheet<PaymentMethod>(
    (context) => EmdSheet(
      title: context.words.payWith,
      children: [
        EmdSlab(
          label: context.words.payWith,
          choice: true,
          children: [
            for (final way in ways)
              EmdRow(
                context.payWay(way),
                obj: way.obj,
                sub: context.payWayHow(way),
                picked: way == chosen,
                onPressed: () => context.closeSheet(way),
              ),
          ],
        ),
      ],
    ),
  );
}

/// What stands for a way to pay.
extension PaymentPicture on PaymentMethod {
  Obj get obj => switch (this) {
    PaymentMethod.upi => Obj.mobile,
    PaymentMethod.card || PaymentMethod.netbanking => Obj.card,
    PaymentMethod.cash => Obj.cash,
    PaymentMethod.atClinic => Obj.hospital,
  };

  EmdIcon get icon => switch (this) {
    PaymentMethod.upi => EmdIcons.phone,
    PaymentMethod.card => EmdIcons.creditCard,
    PaymentMethod.netbanking => EmdIcons.bank,
    PaymentMethod.cash => EmdIcons.cash,
    PaymentMethod.atClinic => EmdIcons.hospital,
  };
}

/// The ways to pay as keys side by side, where the choice stays in view.
class PayWayKeys extends StatelessWidget {
  const PayWayKeys(this.ways, {super.key, required this.chosen, required this.onChanged});
  final List<PaymentMethod> ways;
  final PaymentMethod chosen;
  final ValueChanged<PaymentMethod>? onChanged;

  @override
  Widget build(BuildContext context) => EmdKeys([
    for (final way in ways)
      KeyItem(
        context.payWay(way),
        icon: way.icon,
        on: way == chosen,
        say: '${context.payWay(way)}, ${context.payWayHow(way)}',
        onPressed: onChanged == null ? null : () => onChanged!(way),
      ),
  ], columns: ways.length < 3 ? 3 : ways.length);
}

/// While a UPI app or a bank answers. Put it alone on the page and ask the server again and again meanwhile.
class PayWait extends StatelessWidget {
  const PayWait({
    super.key,
    required this.way,
    required this.paise,
    required this.to,
    this.number,
    this.silent = false,
    required this.onCheck,
    this.onOpen,
  });
  final PaymentMethod way;
  final int paise;

  /// Who gets the money.
  final String to;

  /// The number of the order, to read out.
  final String? number;

  /// The last question got no answer. Then nobody knows whether it was paid, and the page says exactly that.
  final bool silent;
  final VoidCallback onCheck;

  /// Opens the UPI app or the page of the bank once more.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final w = context.words, upi = way == PaymentMethod.upi, amount = context.say.money(paise);
    return EmdMoment(
      upi ? w.payOpenUpi : w.payAskingBank,
      obj: way.obj,
      words: upi ? w.payApprove(amount, to) : w.payStay(amount, to),
      children: [
        if (silent) ...[
          EmdNote(w.payNoAnswerWhy, title: w.payNoAnswer, tone: Tone.warn, alert: true),
          EmdButton.secondary(w.payCheckAgain, onPressed: onCheck),
        ] else ...[
          EmdWait(w.payWaiting, center: true),
          if (onOpen != null) EmdButton.quiet(w.payOpenAgain, onPressed: onOpen),
        ],
        if (number != null) Words.small(w.payNumber(number!), center: true),
      ],
    );
  }
}

/// The server says that it was not paid. Only then may a screen claim that nothing was charged.
class PayFailed extends StatelessWidget {
  const PayFailed({super.key, this.why, this.onOther});

  /// Null: the server gave no reason, so nothing is said about the money.
  final OrderPaymentFailure? why;

  /// Asks for another way to pay.
  final VoidCallback? onOther;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdNote(
      switch (why) {
        OrderPaymentFailure.timedOut => w.payTimedOut,
        OrderPaymentFailure.declined => w.payDeclined,
        null => null,
      },
      title: w.payNotDone,
      tone: Tone.bad,
      alert: true,
      action: onOther == null ? null : w.payAnotherWay,
      onAction: onOther,
    );
  }
}
