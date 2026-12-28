import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import 'order_words.dart';

/// Every medicine of an order with its pack and its price.
class ItemsSheet extends StatelessWidget {
  const ItemsSheet(this.items, {super.key, required this.title, required this.foot});
  final List<(Product, int paise)> items;
  final String title;
  final List<Widget> foot;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: title,
    foot: foot,
    children: [
      EmdSlab(
        children: [
          for (final (product, paise) in items)
            EmdRow(
              product.name,
              obj: product.obj,
              sub: [if (product.generic) context.words.pharmacyGeneric, context.packOf(product)].join(', '),
              value: context.say.money(paise),
            ),
        ],
      ),
    ],
  );
}
