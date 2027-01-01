import 'package:emd_frame/emd_frame.dart';

import 'pm_bill_screen.dart';
import 'pm_bills_screen.dart';
import 'pm_count_screen.dart';
import 'pm_dispense_screen.dart';
import 'pm_item_screen.dart';
import 'pm_paper_screen.dart';
import 'pm_queue_screen.dart';
import 'pm_refills_screen.dart';
import 'pm_register_screen.dart';
import 'pm_sale_screen.dart';
import 'pm_stock_screen.dart';
import 'pm_ward_screen.dart';

List<EmdScreen> pharmacyScreens() => [
  EmdScreen('pmQueue', '/pharmacy', (_) => const PmQueueScreen(), wide: true),
  EmdScreen('pmDispense', '/pharmacy/give/:id', (p) => PmDispenseScreen(id: p.id), sample: const {'id': 'A9'}),
  EmdScreen('pmSale', '/pharmacy/sale', (_) => const PmSaleScreen()),
  EmdScreen('pmPaper', '/pharmacy/paper', (_) => const PmPaperScreen(), wide: true),
  EmdScreen('pmBills', '/pharmacy/bills', (_) => const PmBillsScreen(), wide: true),
  EmdScreen('pmBill', '/pharmacy/bills/:id', (p) => PmBillScreen(id: p.id), sample: const {'id': 'M2042'}),
  EmdScreen('pmRefills', '/pharmacy/refills', (_) => const PmRefillsScreen(), wide: true),
  EmdScreen('pmStock', '/pharmacy/stock', (_) => const PmStockScreen(), wide: true),
  EmdScreen('pmItem', '/pharmacy/stock/:id', (p) => PmItemScreen(id: p.id), sample: const {'id': 'telmisartan'}),
  EmdScreen('pmCount', '/pharmacy/count', (_) => const PmCountScreen()),
  EmdScreen('pmRegister', '/pharmacy/register', (_) => const PmRegisterScreen(), wide: true),
  EmdScreen('pmWard', '/pharmacy/ward', (_) => const PmWardScreen(), wide: true),
];
