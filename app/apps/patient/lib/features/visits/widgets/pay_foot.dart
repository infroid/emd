import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/emergency_line.dart';
import '../payment_controller.dart';

/// The consent to a visit that is not in person, and the one button. What it does follows from where the last press stands.
class PayFoot extends StatelessWidget {
  const PayFoot(
    this.order,
    this.step, {
    super.key,
    required this.way,
    required this.registration,
    required this.agreed,
    required this.missed,
    required this.onAgree,
    required this.onPay,
    required this.onLook,
  });
  final VisitOrder order;
  final PayStep step;
  final PaymentMethod way;

  /// The number of the doctor in the register of their council. Null while it loads.
  final String? registration;
  final bool agreed;

  /// It was needed for a press on Pay and is not ticked.
  final bool missed;
  final ValueChanged<bool>? onAgree;
  final VoidCallback onPay, onLook;

  @override
  Widget build(BuildContext context) => EmdFoot(
    children: [
      if (order.remote)
        EmdCheck(
          _consent(context),
          on: agreed,
          wrong: missed,
          note: missed ? context.words.visitsAgreeFirst : null,
          onChanged: onAgree,
        ),
      const EmergencyLine(),
      _button(context),
    ],
  );

  /// For a lawyer to confirm: the words of the consent to a visit from afar.
  String _consent(BuildContext context) {
    final w = context.words, kind = order.kind.name, number = registration;
    return number == null ? w.visitsAgreePlain(kind) : w.visitsAgree(kind, number.replaceAll(' ', '\u00a0'));
  }

  Widget _button(BuildContext context) {
    final w = context.words, amount = context.say.money(order.price.totalPaise), step = this.step;
    if (step is Unsure && step.why is! Offline) {
      return EmdButton(step.looking ? w.visitsChecking : w.payCheckAgain, onPressed: step.looking ? null : onLook);
    }
    if (step is Unsure) return EmdButton(w.visitsTryAgain(amount), onPressed: onPay);
    if (way == PaymentMethod.atClinic) return EmdButton(w.visitsBookAtClinic, onPressed: onPay);
    return EmdButton(order.payment == null ? w.visitsPay(amount) : w.visitsTryAgain(amount), onPressed: onPay);
  }
}
