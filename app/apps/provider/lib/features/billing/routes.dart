import 'package:emd_frame/emd_frame.dart';

import 'bl_bill_screen.dart';
import 'bl_bills_screen.dart';
import 'bl_claim_screen.dart';
import 'bl_claims_screen.dart';
import 'bl_day_screen.dart';
import 'bl_new_screen.dart';
import 'bl_stay_screen.dart';
import 'bl_stays_screen.dart';

List<EmdScreen> billingScreens() => [
  EmdScreen('blBills', '/billing', (_) => const BlBillsScreen(), wide: true),
  EmdScreen('blBill', '/billing/bill/:id', (p) => BlBillScreen(id: p.id), sample: const {'id': '4127'}),
  EmdScreen('blNew', '/billing/new', (_) => const BlNewScreen(), wide: true),
  EmdScreen('blStays', '/billing/stays', (_) => const BlStaysScreen(), wide: true),
  EmdScreen('blStay', '/billing/stays/:id', (p) => BlStayScreen(id: p.id), sample: const {'id': '318'}),
  EmdScreen('blClaims', '/billing/claims', (_) => const BlClaimsScreen(), wide: true),
  EmdScreen('blClaim', '/billing/claims/:id', (p) => BlClaimScreen(id: p.id), sample: const {'id': 'c3'}),
  EmdScreen('blDay', '/billing/day', (_) => const BlDayScreen(), wide: true),
];
