import 'package:vector_math/vector_math.dart';

/// The figures. Which one to show is the choice of the person, never a guess.
enum BodyFigure {
  one('f', tall: 1.711),
  two('m', tall: 1.781);

  const BodyFigure(this.letter, {required this.tall});

  /// Its files begin with this.
  final String letter;

  /// Metres, from the floor to the crown.
  final double tall;
}

/// One file of the body: one net with its parts.
enum BodyNetKind { person, glass, muscles, bones, organs, vessels, nerves }

/// What one can look at. The face stays the same person in every view, so nobody meets a skull or a stranger.
enum BodyLayer {
  skin([]),
  muscles([BodyNetKind.muscles, BodyNetKind.bones]),
  bones([BodyNetKind.bones]),
  organs([BodyNetKind.organs]),
  vessels([BodyNetKind.vessels]),
  nerves([BodyNetKind.nerves]);

  const BodyLayer(this.nets);

  /// What lies under the skin in this view.
  final List<BodyNetKind> nets;

  /// What has to be read before this view can be seen.
  List<BodyNetKind> get needs => nets.isEmpty ? const [] : [BodyNetKind.glass, ...nets];
}

/// What one can touch: a bone, a muscle with all its heads, an organ. Its places are in metres, from the floor and from the middle line.
class BodyPart {
  BodyPart({
    required this.net,
    required this.id,
    required this.name,
    required this.medical,
    required this.side,
    required this.hidden,
    required this.along,
    required this.firstFace,
    required this.faces,
    required this.firstPoint,
    required this.points,
    this.truth,
    this.mirrored = false,
    this.lies,
  });

  final BodyNetKind net;

  /// Its number in the net.
  final int id;

  /// The word people use, and the one doctors use.
  final String name, medical;

  /// 'Left', 'Right' or empty.
  final String side;

  /// Only shown when someone asks for it, because it would cover all the rest.
  final bool hidden;

  /// So many of the parts after it come along when it is taken out: the jaw and the teeth with the skull.
  final int along;
  final int firstFace, faces, firstPoint, points;

  /// The file with its true form: as it was measured, in fine detail, alone. Left and right share one, so the right one is [mirrored].
  final String? truth;
  final bool mirrored;

  /// How the true form lies in this figure: it is turned, made as large, and moved to its place.
  final Matrix4? lies;

  /// The room it takes, with what comes along.
  final box = Aabb3();
  Vector3 get middle => box.center;
  Vector3 get size => box.max - box.min;

  /// The heart is the only one that moves by itself.
  bool get beats => name == 'Heart';

  @override
  String toString() => side.isEmpty ? name : '$name, ${side.toLowerCase()}';
}

/// Whose models these are. Their licence (CC BY 4.0) asks every app that shows the body to show this line too.
const bodyCredit =
    'Body: BodyParts3D (DBCLS) and Human Reference Atlas (HuBMAP, NIH), CC BY 4.0, changed and completed. '
    'Figures: drawn with AI, no real people.';
