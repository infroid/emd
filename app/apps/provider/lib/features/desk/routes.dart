import 'package:emd_frame/emd_frame.dart';

import 'fd_admit_form_screen.dart';
import 'fd_admit_screen.dart';
import 'fd_booked_screen.dart';
import 'fd_calls_screen.dart';
import 'fd_close_screen.dart';
import 'fd_due_screen.dart';
import 'fd_fee_screen.dart';
import 'fd_find_screen.dart';
import 'fd_late_screen.dart';
import 'fd_more_screen.dart';
import 'fd_person_screen.dart';
import 'fd_receipt_screen.dart';
import 'fd_today_screen.dart';
import 'fd_token_screen.dart';
import 'fd_tv_screen.dart';
import 'fd_walk_in_screen.dart';
import 'fd_week_screen.dart';

List<EmdScreen> deskScreens() => [
  EmdScreen('fdToday', '/desk', (_) => const FdTodayScreen(), wide: true),
  EmdScreen('fdWeek', '/desk/week', (_) => const FdWeekScreen(), wide: true),
  EmdScreen('fdCalls', '/desk/calls', (_) => const FdCallsScreen(), wide: true),
  EmdScreen('fdClose', '/desk/day-end', (_) => const FdCloseScreen()),
  EmdScreen('fdDue', '/desk/due', (_) => const FdDueScreen()),
  EmdScreen('fdWalkIn', '/desk/walk-in', (p) => FdWalkInScreen(person: p['who']), wide: true),
  EmdScreen('fdToken', '/desk/tokens/:id', (p) => FdTokenScreen(id: p.id), sample: const {'id': 'A15'}),
  EmdScreen('fdPerson', '/desk/people/:id', (p) => FdPersonScreen(id: p.id), sample: const {'id': 'sushma'}),
  EmdScreen('fdFee', '/desk/tokens/:id/fee', (p) => FdFeeScreen(id: p.id), sample: const {'id': 'A13'}),
  EmdScreen('fdReceipt', '/desk/tokens/:id/receipt', (p) => FdReceiptScreen(id: p.id), sample: const {'id': 'A12'}),
  EmdScreen('fdFind', '/desk/find', (_) => const FdFindScreen()),
  EmdScreen('fdBooked', '/desk/booked/:id', (p) => FdBookedScreen(id: p.id), sample: const {'id': '1-A-630'}),
  EmdScreen('fdLate', '/desk/late/:id', (p) => FdLateScreen(id: p.id), sample: const {'id': 'B'}),
  EmdScreen('fdAdmit', '/desk/admit', (_) => const FdAdmitScreen()),
  EmdScreen('fdAdmitForm', '/desk/admit/:id', (p) => FdAdmitFormScreen(id: p.id), sample: const {'id': 'suresh'}),
  EmdScreen('fdMore', '/desk/more', (_) => const FdMoreScreen()),
  EmdScreen('fdTv', '/screen', (_) => const FdTvScreen(), open: true, wide: true),
];
