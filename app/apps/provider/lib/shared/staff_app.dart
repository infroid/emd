import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';

import 'role.dart';

/// The four apps for staff that stand beside the patient's app, each with its own icon on the phone. A person picks once where they work,
/// and the app shows what belongs there: the same nurse sees a ward in a hospital and a list of homes on a visiting day.
enum StaffApp {
  owner(
    Obj.hospital,
    places: [StaffRole.owner, StaffRole.hospitalOwner, StaffRole.headOffice],
    jobs: [StaffRole.hospital, StaffRole.store],
  ),
  reception(
    Obj.deskbell,
    places: [StaffRole.desk, StaffRole.hospitalDesk],
    jobs: [StaffRole.billing, StaffRole.pharmacy],
  ),
  doctor(
    Obj.doctor,
    places: [StaffRole.doctor, StaffRole.clinicDoctor, StaffRole.consultant, StaffRole.homeDoctor],
    jobs: [StaffRole.pathologist, StaffRole.scan],
  ),
  nurse(
    Obj.nurse,
    places: [StaffRole.ownNurse, StaffRole.clinicNurse, StaffRole.nurse, StaffRole.homeNurse],
    jobs: [StaffRole.lab],
  );

  const StaffApp(this.obj, {required this.places, required this.jobs});
  final Obj obj;

  /// Where somebody with this work can be: on their own, a small clinic, a hospital, at home.
  final List<StaffRole> places;

  /// Other work in a hospital that uses the same app.
  final List<StaffRole> jobs;

  List<StaffRole> get roles => [...places, ...jobs];

  static StaffApp? of(StaffRole role) => values.where((a) => a.roles.contains(role)).firstOrNull;

  /// The app this build was made for: `--dart-define=EMD_APP=nurse`. Null: all in one. In the preview one build serves them all, and the
  /// page `nurse.html` is the app of the nurse.
  static final StaffApp? built = values.where((a) => a.name == _asked).firstOrNull;
  static final String? _asked = const bool.hasEnvironment('EMD_APP')
      ? const String.fromEnvironment('EMD_APP')
      : isPreview
      ? Uri.base.pathSegments.lastOrNull?.split('.').first
      : null;
}

/// The picture of a place of work, beside its name.
extension PlaceOfWork on StaffRole {
  Obj get place => switch (this) {
    StaffRole.doctor || StaffRole.ownNurse => Obj.user,
    StaffRole.owner || StaffRole.desk || StaffRole.clinicDoctor || StaffRole.clinicNurse => Obj.shop,
    StaffRole.hospitalOwner || StaffRole.hospitalDesk || StaffRole.consultant || StaffRole.nurse => Obj.hospital,
    StaffRole.homeDoctor || StaffRole.homeNurse => Obj.home,
    StaffRole.headOffice => Obj.pin,
    _ => obj,
  };
}
