import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/app/screens.dart';
import 'package:emd_test/emd_test.dart';

void main() => testEveryScreen(
  allScreens,
  (first) => PatientApp(first: first),
  signs: const {
    'abhaConsentDetail',
    'abhaConsentReq',
    'abhaEmergency',
    'consentArtefact',
    'dietSheet',
    'payment',
    'researchDetail', // an article: it is opened to be read
  },
);
