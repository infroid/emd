import 'package:emd_frame/emd_frame.dart';

import 'add_contact_screen.dart';
import 'contacts_screen.dart';
import 'edit_medical_screen.dart';
import 'incident_detail_screen.dart';
import 'incidents_screen.dart';
import 'medical_screen.dart';
import 'sos_active_screen.dart';
import 'sos_pending_screen.dart';
import 'sos_screen.dart';

List<EmdScreen> emergencyScreens() => [
  EmdScreen('sos', '/sos', (_) => const SosScreen(), tab: 2),
  EmdScreen('sosPending', '/sos/ask', (p) => SosPendingScreen(pretend: p.has('pretend')), sample: _pretend),
  EmdScreen('sosActive', '/sos/running', (p) => SosActiveScreen(pretend: p.has('pretend')), sample: _pretend),
  EmdScreen('contacts', '/sos/contacts', (_) => const ContactsScreen()),
  EmdScreen('addContact', '/sos/contacts/edit', (p) => AddContactScreen(id: p['id'])),
  EmdScreen('medical', '/sos/medical-id', (_) => const MedicalScreen()),
  EmdScreen('editMedical', '/sos/medical-id/edit', (_) => const EditMedicalScreen()),
  EmdScreen('incidents', '/sos/past', (_) => const IncidentsScreen()),
  EmdScreen('incidentDetail', '/sos/past/:id', (p) => IncidentDetailScreen(id: p.id), sample: const {'id': 'inc3'}),
];

/// Without an SOS there is nothing to see on these two. In the mock this starts one, a real server never gets it from an address.
const _pretend = {'pretend': 'true'};
