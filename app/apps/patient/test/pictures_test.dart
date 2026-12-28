@Tags(['pictures'])
library;

import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/app/screens.dart';
import 'package:emd_test/emd_test.dart';

void main() => drawEveryScreen(allScreens, (first) => PatientApp(first: first));
