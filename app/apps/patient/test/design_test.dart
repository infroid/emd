@Tags(['pictures'])
library;

import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/app/screens.dart';
import 'package:emd_test/emd_test.dart';

/// Every screen for Claude Design, see [writeForDesign].
void main() => writeForDesign('patient', allScreens, (first) => PatientApp(first: first));
