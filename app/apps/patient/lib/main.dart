import 'package:emd_frame/emd_frame.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'shared/uses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await startEmd(const PatientApp(), found: [keptProvider.overrideWithValue(await openKept())]);
}
