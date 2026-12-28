import 'package:emd_frame/emd_frame.dart';

import 'chat_screen.dart';
import 'doc_profile_screen.dart';
import 'doc_results_screen.dart';
import 'doctors_screen.dart';
import 'pcp_picker_screen.dart';
import 'specialties_screen.dart';
import 'specialty_docs_screen.dart';

List<EmdScreen> doctorsScreens() => [
  EmdScreen('doctors', '/doctors', (_) => const DoctorsScreen(), tab: 3),
  EmdScreen('specialties', '/doctors/specialities', (_) => const SpecialtiesScreen()),
  EmdScreen(
    'specialtyDocs',
    '/doctors/specialities/:id',
    (p) => SpecialtyDocsScreen(id: p.id),
    sample: const {'id': 'cardiology'},
  ),
  EmdScreen(
    'docResults',
    '/doctors/results',
    (p) => DocResultsScreen(q: p['q'], speciality: p['speciality'], kind: p['kind']),
  ),
  EmdScreen('pcpPicker', '/doctors/family-doctor', (_) => const PcpPickerScreen()),
  EmdScreen(
    'docProfile',
    '/doctors/:id',
    (p) => DocProfileScreen(id: p.id, kind: p['kind']),
    sample: const {'id': 'rao'},
  ),
  EmdScreen('chat', '/doctors/:id/chat', (p) => ChatScreen(id: p.id), sample: const {'id': 'rao'}),
];
