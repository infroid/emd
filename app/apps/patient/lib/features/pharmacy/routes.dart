import 'package:emd_frame/emd_frame.dart';

import 'order_done_screen.dart';
import 'order_track_screen.dart';
import 'orders_screen.dart';
import 'pharmacy_checkout_screen.dart';
import 'pharmacy_pick_screen.dart';
import 'pharmacy_screen.dart';
import 'refill_cart_screen.dart';

List<EmdScreen> pharmacyScreens() => [
  EmdScreen('pharmacy', '/pharmacy', (_) => const PharmacyScreen()),
  EmdScreen(
    'refillCart',
    '/pharmacy/cart',
    (p) => RefillCartScreen(add: p['add'], generic: p.has('generic'), pharmacy: p['pharmacy']),
  ),
  EmdScreen(
    'pharmacyPick',
    '/pharmacy/choose',
    (p) => PharmacyPickScreen(items: p.list('items'), pharmacy: p['pharmacy']),
    sample: const {'items': 'med1,med2'},
  ),
  EmdScreen(
    'pharmacyCheckout',
    '/pharmacy/checkout',
    (p) => PharmacyCheckoutScreen(items: p.list('items'), pharmacy: p['pharmacy'] ?? '', mode: p['mode']),
    sample: const {'items': 'med1,med2', 'pharmacy': 'maple'},
  ),
  EmdScreen('orders', '/orders', (_) => const OrdersScreen()),
  EmdScreen('orderDone', '/orders/:id/done', (p) => OrderDoneScreen(id: p.id), sample: const {'id': 'ord1'}),
  EmdScreen(
    'orderTrack',
    '/orders/:id',
    (p) => OrderTrackScreen(id: p.id, fresh: p.has('fresh')),
    sample: const {'id': 'ord1'},
  ),
];
