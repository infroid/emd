import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

/// Opens the page of something that a message, an event or a search hit is about.
extension OpenThing on BuildContext {
  void openThing(ThingRef thing) {
    final id = {'id': thing.id};
    switch (thing.kind) {
      case ThingKind.record:
        open('recordDetail', id);
      case ThingKind.medicine:
        open('rxDetail', id);
      case ThingKind.visit:
        open('apptDetail', id);
      case ThingKind.doctor:
        open('docProfile', id);
      case ThingKind.speciality when thing.id == 'pharmacy':
        open('pharmacy');
      case ThingKind.speciality when thing.id == 'emergency':
        start('sos');
      case ThingKind.speciality:
        open('specialtyDocs', id);
      case ThingKind.bodyPart:
        open('organ', id);
      case ThingKind.consent:
        open('abhaConsentDetail', id);
      case ThingKind.consentRequest:
        open('abhaConsentReq', id);
      case ThingKind.order:
        open('orderTrack', id);
      case ThingKind.emergencyRequest:
        open('incidentDetail', id);
      case ThingKind.carer:
        open('carer', id);
      case ThingKind.caredPerson:
        open('caredPerson', id);
    }
  }
}
