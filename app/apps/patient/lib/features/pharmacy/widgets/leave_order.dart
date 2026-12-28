import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

/// Away from an order that was just placed. The cart and the payment behind it are done, so it goes back to where the cart was opened
/// from, or to the start.
void leaveOrder(BuildContext context) => context.backTo('refillCart') ? context.back<void>() : context.start('home');
