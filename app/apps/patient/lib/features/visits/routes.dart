import 'package:emd_frame/emd_frame.dart';

import 'appointments_screen.dart';
import 'appt_detail_screen.dart';
import 'booking_done_screen.dart';
import 'booking_screen.dart';
import 'payment_screen.dart';
import 'queue_screen.dart';
import 'video_screen.dart';

List<EmdScreen> visitsScreens() => [
  EmdScreen(
    'booking',
    '/doctors/:id/book',
    (p) => BookingScreen(id: p.id, kind: p['kind'], move: p['move']),
    sample: const {'id': 'rao'},
  ),
  EmdScreen('payment', '/visit-orders/:id', (p) => PaymentScreen(id: p.id), sample: const {'id': 'vo4'}),
  EmdScreen('bookingDone', '/visit-orders/:id/done', (p) => BookingDoneScreen(id: p.id), sample: const {'id': 'vo1'}),
  EmdScreen('appointments', '/visits', (_) => const AppointmentsScreen()),
  EmdScreen('apptDetail', '/visits/:id', (p) => ApptDetailScreen(id: p.id), sample: const {'id': '1'}),
  EmdScreen('queue', '/visits/:id/queue', (p) => QueueScreen(id: p.id), sample: const {'id': '1'}),
  EmdScreen('video', '/visits/:id/call', (p) => VideoScreen(id: p.id), sample: const {'id': '1'}),
];
