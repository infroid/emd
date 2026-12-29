import 'package:emd_frame/emd_frame.dart';

import 'claims_screen.dart';
import 'insurance_screen.dart';

List<EmdScreen> insuranceScreens() => [
  EmdScreen('insurance', '/you/insurance', (_) => const InsuranceScreen()),
  EmdScreen('claims', '/you/claims', (_) => const ClaimsScreen()),
];
