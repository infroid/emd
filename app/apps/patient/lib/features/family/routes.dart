import 'package:emd_frame/emd_frame.dart';

import 'emergency_auth_screen.dart';
import 'family_member_screen.dart';
import 'family_screen.dart';
import 'shared_records_screen.dart';

List<EmdScreen> familyScreens() => [
  EmdScreen('family', '/you/family', (_) => const FamilyScreen()),
  EmdScreen(
    'familyMember',
    '/you/family/shares/:id',
    (p) => FamilyMemberScreen(id: p.id),
    sample: const {'id': 'share-aanya'},
  ),
  EmdScreen(
    'sharedRecords',
    '/you/family/shares/:id/records',
    (p) => SharedRecordsScreen(id: p.id),
    sample: const {'id': 'share-aanya'},
  ),
  EmdScreen(
    'emergencyAuth',
    '/you/family/emergency/:id',
    (p) => EmergencyAuthScreen(id: p.id),
    sample: const {'id': 'auth1'},
  ),
];
