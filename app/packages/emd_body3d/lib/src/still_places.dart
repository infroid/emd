// Made from the nets by test/still_places_test.dart. To make it again: flutter test test/still_places_test.dart --dart-define=WRITE=true
import 'body_motion.dart';
import 'body_part.dart';
import 'body_place.dart';

/// A room in the body seen from the front, in metres from the middle line and from the floor.
typedef StillRoom = ({double left, double top, double right, double bottom});

/// What the still picture of a view shows.
StillRoom stillArea(BodyFigure figure, BodyLayer view) {
  final (at, half, _) = BodyMotion.frame(figure, view);
  final side = view == BodyLayer.organs ? .38 : .46;
  return (left: -side, top: at + half, right: side, bottom: at - half);
}

/// Where the parts that can have a mark lie on the still picture.
final stillPlaces = <BodyFigure, Map<BodyPlace, StillRoom>>{
  BodyFigure.one: {
    const BodyPlace(BodyLayer.organs, 'Brain'): (left: -0.095, top: 1.573, right: 0.095, bottom: 1.356),
    const BodyPlace(BodyLayer.organs, 'Eyes'): (left: -0.059, top: 1.466, right: 0.059, bottom: 1.428),
    const BodyPlace(BodyLayer.organs, 'Ears'): (left: -0.116, top: 1.444, right: 0.116, bottom: 1.377),
    const BodyPlace(BodyLayer.organs, 'Voice box'): (left: -0.017, top: 1.326, right: 0.019, bottom: 1.281),
    const BodyPlace(BodyLayer.organs, 'Thyroid'): (left: -0.015, top: 1.293, right: 0.019, bottom: 1.253),
    const BodyPlace(BodyLayer.organs, 'Lungs'): (left: -0.091, top: 1.251, right: 0.102, bottom: 1.065),
    const BodyPlace(BodyLayer.organs, 'Heart'): (left: -0.037, top: 1.248, right: 0.077, bottom: 1.107),
    const BodyPlace(BodyLayer.organs, 'Liver'): (left: -0.081, top: 1.120, right: 0.060, bottom: 1.010),
    const BodyPlace(BodyLayer.organs, 'Gallbladder'): (left: -0.047, top: 1.078, right: 0.008, bottom: 0.986),
    const BodyPlace(BodyLayer.organs, 'Stomach'): (left: -0.015, top: 1.105, right: 0.079, bottom: 0.997),
    const BodyPlace(BodyLayer.organs, 'Pancreas'): (left: -0.033, top: 1.051, right: 0.049, bottom: 0.969),
    const BodyPlace(BodyLayer.organs, 'Kidneys'): (left: -0.059, top: 1.057, right: 0.062, bottom: 0.930),
    const BodyPlace(BodyLayer.organs, 'Small bowel'): (left: -0.076, top: 1.042, right: 0.102, bottom: 0.769),
    const BodyPlace(BodyLayer.bones, 'Jaw'): (left: -0.086, top: 1.414, right: 0.081, bottom: 1.321),
    const BodyPlace(BodyLayer.bones, 'Thigh bone', 'Left'): (left: 0.030, top: 0.786, right: 0.160, bottom: 0.385),
    const BodyPlace(BodyLayer.bones, 'Kneecap', 'Left'): (left: 0.046, top: 0.415, right: 0.090, bottom: 0.380),
    const BodyPlace(BodyLayer.muscles, 'Biceps', 'Left'): (left: 0.125, top: 1.242, right: 0.199, bottom: 0.911),
    const BodyPlace(BodyLayer.vessels, 'Heart'): (left: -0.032, top: 1.240, right: 0.070, bottom: 1.113),
    const BodyPlace(BodyLayer.vessels, 'Main artery'): (left: -0.035, top: 1.225, right: 0.032, bottom: 0.911),
    const BodyPlace(BodyLayer.nerves, 'Spinal cord'): (left: -0.007, top: 1.395, right: 0.008, bottom: 0.975),
    const BodyPlace(BodyLayer.lymph, 'Spleen'): (left: 0.036, top: 1.087, right: 0.081, bottom: 1.030),
  },
  BodyFigure.two: {
    const BodyPlace(BodyLayer.organs, 'Brain'): (left: -0.098, top: 1.705, right: 0.095, bottom: 1.471),
    const BodyPlace(BodyLayer.organs, 'Eyes'): (left: -0.059, top: 1.595, right: 0.063, bottom: 1.554),
    const BodyPlace(BodyLayer.organs, 'Ears'): (left: -0.120, top: 1.577, right: 0.118, bottom: 1.505),
    const BodyPlace(BodyLayer.organs, 'Voice box'): (left: -0.022, top: 1.436, right: 0.023, bottom: 1.365),
    const BodyPlace(BodyLayer.organs, 'Thyroid'): (left: -0.028, top: 1.383, right: 0.027, bottom: 1.341),
    const BodyPlace(BodyLayer.organs, 'Lungs'): (left: -0.117, top: 1.344, right: 0.121, bottom: 1.107),
    const BodyPlace(BodyLayer.organs, 'Heart'): (left: -0.054, top: 1.343, right: 0.086, bottom: 1.149),
    const BodyPlace(BodyLayer.organs, 'Liver'): (left: -0.129, top: 1.174, right: 0.077, bottom: 1.020),
    const BodyPlace(BodyLayer.organs, 'Gallbladder'): (left: -0.080, top: 1.120, right: 0.003, bottom: 1.007),
    const BodyPlace(BodyLayer.organs, 'Stomach'): (left: -0.038, top: 1.143, right: 0.103, bottom: 1.033),
    const BodyPlace(BodyLayer.organs, 'Pancreas'): (left: -0.063, top: 1.064, right: 0.072, bottom: 0.993),
    const BodyPlace(BodyLayer.organs, 'Kidneys'): (left: -0.109, top: 1.074, right: 0.098, bottom: 0.950),
    const BodyPlace(BodyLayer.organs, 'Small bowel'): (left: -0.109, top: 1.068, right: 0.111, bottom: 0.774),
    const BodyPlace(BodyLayer.bones, 'Jaw'): (left: -0.088, top: 1.544, right: 0.081, bottom: 1.435),
    const BodyPlace(BodyLayer.bones, 'Thigh bone', 'Left'): (left: 0.054, top: 0.797, right: 0.159, bottom: 0.408),
    const BodyPlace(BodyLayer.bones, 'Kneecap', 'Left'): (left: 0.098, top: 0.437, right: 0.137, bottom: 0.403),
    const BodyPlace(BodyLayer.muscles, 'Biceps', 'Left'): (left: 0.146, top: 1.342, right: 0.256, bottom: 0.982),
    const BodyPlace(BodyLayer.vessels, 'Heart'): (left: -0.047, top: 1.332, right: 0.078, bottom: 1.159),
    const BodyPlace(BodyLayer.vessels, 'Main artery'): (left: -0.052, top: 1.312, right: 0.040, bottom: 0.934),
    const BodyPlace(BodyLayer.nerves, 'Spinal cord'): (left: -0.008, top: 1.519, right: 0.008, bottom: 1.005),
    const BodyPlace(BodyLayer.lymph, 'Spleen'): (left: 0.055, top: 1.105, right: 0.115, bottom: 1.036),
  },
};
