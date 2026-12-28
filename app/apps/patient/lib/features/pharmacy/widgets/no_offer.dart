import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Back to an earlier step of the order, or to it for the first time when somebody came here by a link.
void backToStep(BuildContext context, String step, Map<String, String> params) {
  if (!context.backTo(step)) context.swap(step, params);
}

/// The server can not make an offer for this list. Null for a refusal that is about something else.
Widget? noOfferFor(BuildContext context, String code) {
  final w = context.words;
  final title = switch (code) {
    'nothing_chosen' => w.pharmacyNothingToOrder,
    'product_gone' || 'invalid_fields' => w.pharmacyNotForSale,
    _ => null,
  };
  if (title == null) return null;
  return EmdEmpty(
    title,
    obj: Obj.pillbottle,
    action: w.pharmacyChangeList,
    onAction: () => backToStep(context, 'refillCart', const {}),
  );
}
