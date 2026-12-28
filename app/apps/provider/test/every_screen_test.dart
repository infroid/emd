import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/screens.dart';
import 'package:emd_test/emd_test.dart';

// a prescription, for who signs it and who takes it, and a consent need every word
void main() =>
    testEveryScreen(allScreens, (first) => ProviderApp(first: first), signs: {'dxRx', 'pxConsent', 'pxVisit'});
