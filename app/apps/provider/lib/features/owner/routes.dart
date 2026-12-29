import 'package:emd_frame/emd_frame.dart';

import 'ow_approve_screen.dart';
import 'ow_clinic_screen.dart';
import 'ow_day_screen.dart';
import 'ow_decided_screen.dart';
import 'ow_due_screen.dart';
import 'ow_export_screen.dart';
import 'ow_house_screen.dart';
import 'ow_log_screen.dart';
import 'ow_month_screen.dart';
import 'ow_pay_screen.dart';
import 'ow_person_screen.dart';
import 'ow_plan_screen.dart';
import 'ow_prices_screen.dart';
import 'ow_role_screen.dart';
import 'ow_site_screen.dart';
import 'ow_staff_screen.dart';
import 'ow_taken_screen.dart';

List<EmdScreen> ownerScreens() => [
  EmdScreen('owDay', '/owner', (_) => const OwDayScreen(), wide: true),
  EmdScreen('owTaken', '/owner/taken', (_) => const OwTakenScreen(), wide: true),
  EmdScreen('owDue', '/owner/due', (_) => const OwDueScreen()),
  EmdScreen('owMonth', '/owner/month', (_) => const OwMonthScreen(), wide: true),
  EmdScreen('owDecided', '/owner/yes-or-no/decided', (_) => const OwDecidedScreen()),
  EmdScreen('owPay', '/owner/plan/pay', (_) => const OwPayScreen()),
  EmdScreen('owExport', '/owner/plan/data', (_) => const OwExportScreen()),
  EmdScreen('owApprove', '/owner/yes-or-no', (_) => const OwApproveScreen(), wide: true),
  EmdScreen('owStaff', '/owner/people', (_) => const OwStaffScreen(), wide: true),
  EmdScreen('owPerson', '/owner/people/:id', (p) => OwPersonScreen(id: p.id), sample: const {'id': 'sana'}),
  EmdScreen('owRole', '/owner/rights', (_) => const OwRoleScreen(), wide: true),
  EmdScreen('owHouse', '/owner/hospital', (_) => const OwHouseScreen(), wide: true),
  EmdScreen('owClinic', '/owner/clinic', (_) => const OwClinicScreen()),
  EmdScreen('owPrices', '/owner/prices', (_) => const OwPricesScreen(), wide: true),
  EmdScreen('owSite', '/owner/web-page', (_) => const OwSiteScreen(), wide: true),
  EmdScreen('owLog', '/owner/log', (_) => const OwLogScreen(), wide: true),
  EmdScreen('owPlan', '/owner/plan', (_) => const OwPlanScreen()),
];
