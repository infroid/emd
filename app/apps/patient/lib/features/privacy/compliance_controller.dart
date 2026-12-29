import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

enum RuleTopic {
  privacy(Obj.shield),
  records(Obj.records),
  care(Obj.stethoscope),
  security(Obj.lock);

  const RuleTopic(this.obj);
  final Obj obj;
}

/// A law or a rule we design for. Its words are in the texts of the app, by [name]. [opens] is where the app does what it asks for.
///
/// Only what binds an app for people in India. GDPR, HIPAA, SOC 2 and ISO 27001 are left out: beside the others they read like a certificate
/// that nobody gave us.
///
/// For a lawyer to confirm: the list, what each one asks for, and that none of it reads like a certificate.
@immutable
class Rule {
  const Rule(this.name, this.topic, [this.opens]);
  final String name;
  final RuleTopic topic;
  final String? opens;

  /// It asks for a consent of a fixed form, which the person can look at.
  bool get hasConsentRecord => name == 'abdm';
}

const rules = [
  Rule('dpdp', RuleTopic.privacy, 'dataRights'),
  Rule('abdm', RuleTopic.records, 'abhaHub'),
  Rule('fhir', RuleTopic.records, 'privacy'),
  Rule('telemedicine', RuleTopic.care, 'doctors'),
  Rule('pharmacy', RuleTopic.care, 'pharmacy'),
  Rule('consumer', RuleTopic.care, 'grievance'),
  Rule('nhcx', RuleTopic.care, 'claims'),
  Rule('cert', RuleTopic.security),
  Rule('wcag', RuleTopic.security),
];
