import 'package:emd_frame/emd_frame.dart';

import 'care_invite_screen.dart';
import 'cared_person_screen.dart';
import 'carer_screen.dart';
import 'emergency_auth_screen.dart';
import 'family_member_screen.dart';
import 'family_screen.dart';
import 'invite_carer_screen.dart';
import 'shared_records_screen.dart';

List<EmdScreen> familyScreens() => [
  EmdScreen('family', '/you/family', (_) => const FamilyScreen()),
  EmdScreen('inviteCarer', '/you/family/invite', (_) => const InviteCarerScreen()),
  EmdScreen('carer', '/you/family/carers/:id', (p) => CarerScreen(id: p.id), sample: const {'id': 'carer-aanya'}),
  EmdScreen(
    'caredPerson',
    '/you/family/people/:id',
    (p) => CaredPersonScreen(id: p.id),
    sample: const {'id': 'cared-raj'},
  ),
  EmdScreen(
    'careInvite',
    '/care/:code',
    (p) => CareInviteScreen(code: p['code'] ?? ''),
    sample: const {'code': 'MEE7RA'},
  ),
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
