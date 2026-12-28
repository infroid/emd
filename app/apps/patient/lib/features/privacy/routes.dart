import 'package:emd_frame/emd_frame.dart';

import 'access_log_screen.dart';
import 'ai_access_screen.dart';
import 'compliance_screen.dart';
import 'consent_artefact_screen.dart';
import 'data_rights_screen.dart';
import 'grievance_screen.dart';
import 'privacy_notice_screen.dart';
import 'privacy_screen.dart';

List<EmdScreen> privacyScreens() => [
  EmdScreen('privacy', '/privacy', (_) => const PrivacyScreen()),
  EmdScreen('accessLog', '/privacy/access', (_) => const AccessLogScreen()),
  EmdScreen('compliance', '/privacy/consent', (_) => const ComplianceScreen()),
  EmdScreen('privacyNotice', '/privacy/notice', (p) => PrivacyNoticeScreen(tab: p['tab']), open: true),
  EmdScreen('dataRights', '/privacy/rights', (_) => const DataRightsScreen()),
  EmdScreen('grievance', '/privacy/complaint', (_) => const GrievanceScreen(), open: true),
  EmdScreen('aiAccess', '/privacy/ai', (_) => const AiAccessScreen()),
  EmdScreen(
    'consentArtefact',
    '/privacy/consents/:id',
    (p) => ConsentArtefactScreen(id: p.id, kind: p['kind']),
    sample: const {'id': 'c1', 'kind': 'consent'},
  ),
];
