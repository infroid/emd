@Tags(['pictures'])
library;

import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/screens.dart';
import 'package:emd_test/emd_test.dart';

void main() => drawEveryScreen(allScreens, (first) => ProviderApp(first: first));
