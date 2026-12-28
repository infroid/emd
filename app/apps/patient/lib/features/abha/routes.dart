import 'package:emd_frame/emd_frame.dart';

import 'abha_card_screen.dart';
import 'abha_consent_detail_screen.dart';
import 'abha_consent_req_screen.dart';
import 'abha_consent_screen.dart';
import 'abha_create_screen.dart';
import 'abha_dependents_screen.dart';
import 'abha_emergency_screen.dart';
import 'abha_facilities_screen.dart';
import 'abha_hub_screen.dart';
import 'abha_profile_screen.dart';
import 'abha_records_screen.dart';
import 'abha_scan_screen.dart';

List<EmdScreen> abhaScreens() => [
  EmdScreen('abhaHub', '/abha', (_) => const AbhaHubScreen()),
  EmdScreen('abhaCreate', '/abha/new', (p) => AbhaCreateScreen(auth: p.has('auth'), start: p['start']), open: true),
  EmdScreen('abhaCard', '/abha/card', (_) => const AbhaCardScreen()),
  EmdScreen('abhaProfile', '/abha/details', (_) => const AbhaProfileScreen()),
  EmdScreen('abhaScan', '/abha/scan', (_) => const AbhaScanScreen()),
  EmdScreen('abhaRecords', '/abha/records', (_) => const AbhaRecordsScreen()),
  EmdScreen('abhaFacilities', '/abha/hospitals', (_) => const AbhaFacilitiesScreen()),
  EmdScreen('abhaDependents', '/abha/children', (_) => const AbhaDependentsScreen()),
  EmdScreen('abhaEmergency', '/abha/emergency', (_) => const AbhaEmergencyScreen()),
  EmdScreen('abhaConsent', '/abha/consents', (p) => AbhaConsentScreen(tab: p['tab'])),
  EmdScreen('abhaConsentReq', '/abha/requests/:id', (p) => AbhaConsentReqScreen(id: p.id), sample: const {'id': 'q1'}),
  EmdScreen(
    'abhaConsentDetail',
    '/abha/consents/:id',
    (p) => AbhaConsentDetailScreen(id: p.id),
    sample: const {'id': 'c1'},
  ),
];
