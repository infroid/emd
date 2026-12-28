import 'package:emd_frame/emd_frame.dart';

import 'sk_asks_screen.dart';
import 'sk_buy_screen.dart';
import 'sk_item_screen.dart';
import 'sk_order_screen.dart';
import 'sk_orders_screen.dart';
import 'sk_receive_screen.dart';
import 'sk_stock_screen.dart';

List<EmdScreen> storeScreens() => [
  EmdScreen('skStock', '/store', (_) => const SkStockScreen(), wide: true),
  EmdScreen('skItem', '/store/item/:id', (p) => SkItemScreen(id: p.id), sample: const {'id': 'gloves'}),
  EmdScreen('skBuy', '/store/buy', (_) => const SkBuyScreen(), wide: true),
  EmdScreen('skOrders', '/store/orders', (_) => const SkOrdersScreen(), wide: true),
  EmdScreen('skOrder', '/store/orders/:id', (p) => SkOrderScreen(id: p.id), sample: const {'id': '1187'}),
  EmdScreen('skReceive', '/store/orders/:id/in', (p) => SkReceiveScreen(id: p.id), sample: const {'id': '1189'}),
  EmdScreen('skAsks', '/store/asks', (_) => const SkAsksScreen(), wide: true),
];
