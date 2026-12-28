import 'package:emd_frame/emd_frame.dart';

import 'px_checkin_screen.dart';
import 'px_consent_screen.dart';
import 'px_visit_screen.dart';
import 'wa_book_screen.dart';
import 'wa_follow_screen.dart';

List<EmdScreen> linkPagesScreens() => [
  EmdScreen('waBook', '/samples/booking', (_) => const WaBookScreen(), open: true),
  EmdScreen('waFollow', '/samples/follow-up', (p) => WaFollowScreen(id: p['id']), open: true),
  EmdScreen('pxVisit', '/my-visit/:id', (p) => PxVisitScreen(id: p.id), open: true, sample: const {'id': 'v-sunita'}),
  EmdScreen(
    'pxCheckin',
    '/my-visit/:id/check-in',
    (p) => PxCheckinScreen(id: p.id),
    open: true,
    sample: const {'id': 'v-sunita'},
  ),
  EmdScreen(
    'pxConsent',
    '/my-visit/:id/sharing',
    (p) => PxConsentScreen(id: p.id),
    open: true,
    sample: const {'id': 'v-sunita'},
  ),
];
