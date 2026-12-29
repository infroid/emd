import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';

/// The end of a number, the rest hidden: "•••• 3369".
String lastFour(String number) => '•••• ${endOf(number)}';

/// The last four digits, for a screen reader.
String endOf(String number) => number.length < 4 ? number : number.substring(number.length - 4);

Obj placeObj(AbhaFacility f) => switch (f.kind) {
  AbhaFacilityKind.diagnosticLab => Obj.lab,
  AbhaFacilityKind.pharmacy => Obj.shop,
  _ => Obj.hospital,
};

/// A child without a photo is a picture of a child.
Obj childObj(AbhaChild child) => pictureOf(child.name) ?? Obj.child;

String firstName(String name) => name.split(' ').first;
