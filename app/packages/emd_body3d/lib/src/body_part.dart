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
enum BodyNetKind { person, glass, muscles, bones, organs, vessels, nerves, lymph }

/// What one can look at. The face stays the same person in every view, so nobody meets a skull or a stranger.
enum BodyLayer {
  skin([]),
  muscles([BodyNetKind.muscles, BodyNetKind.bones]),
  bones([BodyNetKind.bones]),
  organs([BodyNetKind.organs]),
  vessels([BodyNetKind.vessels]),
  nerves([BodyNetKind.nerves]),
  lymph([BodyNetKind.lymph]);

  const BodyLayer(this.nets);

  /// What lies under the skin in this view.
  final List<BodyNetKind> nets;

  /// What has to be read before this view can be seen.
  List<BodyNetKind> get needs => nets.isEmpty ? const [] : [BodyNetKind.glass, ...nets];
}

/// A piece of a part with a name of its own: a chamber of the heart, a bone of the wrist. One touches it on the page of the part, where the
/// part stands in its true form.
class BodyDetail {
  const BodyDetail(this.id, this.name, this.medical);

  /// Its number in the true form, from 1.
  final int id;

  /// The word people use, and the one doctors use.
  final String name, medical;

  @override
  String toString() => name;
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
    this.quiet = false,
    this.truth,
    this.mirrored = false,
    this.lies,
    this.room,
    this.turn,
    this.see = 0,
    this.details = const [],
  });

  final BodyNetKind net;

  /// Its number in the net.
  final int id;

  /// The word people use, and the one doctors use.
  final String name, medical;

  /// 'Left', 'Right' or empty.
  final String side;

  /// Only shown when someone asks for it, because it would cover all the rest. A detail of a true form: others cover it from every side.
  final bool hidden;

  /// An outer sex organ. It never stands on the figure and no finger meets it there: only who types its name sees it, alone on its page.
  final bool quiet;

  /// So many of the parts after it come along when it is taken out: the jaw and the teeth with the skull.
  final int along;
  final int firstFace, faces, firstPoint, points;

  /// The file with its true form: as it was measured, in fine detail, alone. Left and right share one, so the right one is [mirrored].
  final String? truth;
  final bool mirrored;

  /// How the true form lies in this figure: it is turned, made as large, and moved to its place.
  final Matrix4? lies;

  /// The room its true form takes on the page when it is more than the simple one: a thin nerve comes with a pale head. Its middle lies in the body.
  final (Vector3 middle, Vector3 size)? room;

  /// How it turns on its way to the page, until it stands upright with its best side in front: a hand hangs with its side to the front, and there
  /// it shows its palm. The line round which it turns, as long as the angle.
  final Vector3? turn;

  /// A detail of a true form: how far one goes round the part to see it best, in radians. His left side lies at a quarter turn.
  final double see;

  /// What it is made of, as far as that has names.
  final List<BodyDetail> details;

  /// The same as a rotation: 0 as it lies in the body, 1 as it stands on its page.
  Quaternion stand(double way) => switch (turn) {
    final round? => Quaternion.axisAngle(round.normalized(), round.length * way),
    null => Quaternion.identity(),
  };

  /// The room it takes in the body, with what comes along.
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
