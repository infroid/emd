import 'package:emd_core/emd_core.dart';

/// The samples of the staff apps count in whole rupees. The contract counts in paise.
extension Rupees on Say {
  String rupees(int rupees) => money(rupees * 100);
}
