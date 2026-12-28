import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/app/screens.dart';
import 'package:emd_test/emd_test.dart';

void main() => testEveryScreen(allScreens, (first) => ProviderApp(first: first), signs: {'dxRx', 'pxConsent'});
