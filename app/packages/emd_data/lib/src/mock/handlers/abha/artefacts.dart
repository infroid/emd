import 'dart:convert';

import '../../mock_server.dart';
import 'link.dart';

/// The record at ABDM behind a request or a consent. One that was given here is written like the sample.
Json artefactOf(MockCall c, Json about) {
  final id = about['artefactId'] as String, usual = c.server.sample('getConsentArtefact') as Json;
  if (id == usual['id']) return usual;
  if (c.server.hasSample('getConsentArtefact', id)) return c.server.sample('getConsentArtefact', id) as Json;
  final raw = jsonDecode(usual['raw'] as String) as Json, detail = raw['consentDetail'] as Json;
  final to = about['to'] as Json, dates = about['recordDates'] as Json?;
  final (code, text) = _purposes[about['purpose']]!;
  raw['timestamp'] = about['givenAt'];
  detail.addAll({
    'consentId': id,
    'createdAt': about['givenAt'],
    'purpose': {'text': text, 'code': code, 'refUri': 'https://abdm.gov.in/consent/purpose'},
    'patient': {'id': linkedAbha(c)?['address']},
    'hiu': _reader(to),
    'requester': {'name': to['name'], 'identifier': _identifier(to['registryCheck'] as Json?)},
    'hiTypes': [for (final kind in about['kinds'] as List) _kinds[kind]],
  });
  (detail['permission'] as Json).addAll({
    if (dates != null) 'dateRange': {'from': '${dates['from']}T00:00:00Z', 'to': '${dates['to']}T23:59:59Z'},
    'dataEraseAt': about['endsAt'],
  });
  return {...usual, 'id': id, 'raw': const JsonEncoder.withIndent('  ').convert(raw)};
}

const _purposes = {
  'care_management': ('CAREMGT', 'Care Management'),
  'break_the_glass': ('BTG', 'Break the Glass'),
  'public_health': ('PUBHLTH', 'Public Health'),
  'healthcare_payment': ('HPAYMT', 'Healthcare Payment'),
  'disease_research': ('DSRCH', 'Disease Specific Healthcare Research'),
  'self_requested': ('PATRQT', 'Self Requested'),
};

const _kinds = {
  'op_consultation': 'OPConsultation',
  'diagnostic_report': 'DiagnosticReport',
  'prescription': 'Prescription',
  'discharge_summary': 'DischargeSummary',
  'immunization': 'ImmunizationRecord',
  'invoice': 'Invoice',
  'wellness': 'WellnessRecord',
  'health_document': 'HealthDocumentRecord',
};

/// The system that reads: the hospital of a doctor, else whoever asked.
Json _reader(Json to) {
  final name = (to['organisation'] ?? to['name']) as String;
  return {'id': '${name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-')}-hiu', 'name': name};
}

Json _identifier(Json? check) => switch (check?['registry']) {
  'doctor_register' => {'type': 'REGNO', 'value': check!['registrationId'], 'system': 'https://www.nmc.org.in'},
  'health_facility_registry' => {
    'type': 'FACILITY',
    'value': check!['registrationId'],
    'system': 'https://facility.abdm.gov.in',
  },
  _ => {'type': 'NAME', 'value': 'UNVERIFIED', 'system': 'none'},
};
