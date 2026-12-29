import 'package:emd_frame/emd_frame.dart';

import 'dx_write_screen.dart';
import 'px_book_screen.dart';
import 'px_chat_screen.dart';
import 'px_checkin_screen.dart';
import 'px_code_screen.dart';
import 'px_consent_screen.dart';
import 'px_queue_screen.dart';
import 'px_visit_screen.dart';

List<EmdScreen> linkPagesScreens() => [
  EmdScreen(
    'dxWrite',
    '/patients/:id/write',
    (p) => DxWriteScreen(id: p.id, name: p['name']),
    sample: const {'id': 'sunita', 'name': 'Sunita Deshmukh'},
  ),
  EmdScreen('pxBook', '/book', (_) => const PxBookScreen(), open: true),
  EmdScreen('pxChat', '/chat', (p) => PxChatScreen(id: p['id']), open: true),
  EmdScreen('pxCode', '/v/:code', (p) => PxCodeScreen(code: p['code']!), open: true, sample: const {'code': '7K2M9Q'}),
  EmdScreen('pxQueue', '/t/:id', (p) => PxQueueScreen(id: p.id), open: true, sample: const {'id': 'A14'}),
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
