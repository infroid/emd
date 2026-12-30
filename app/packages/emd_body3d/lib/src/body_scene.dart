import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_scene/gpu.dart' as gpu;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import 'body_motion.dart';
import 'body_net.dart';
import 'body_part.dart';

/// The model in the engine. It holds no state of its own: every picture is drawn from what [BodyMotion] says.
class BodyScene {
  BodyScene._(this.figure, this.scene, this._root, this._skin, this._hull, this._hullNode);

  static const _package = 'emd_body3d';

  /// A long lens: the body keeps its proportions, nothing near the eye grows large.
  static const _lens = 22 * math.pi / 180;

  /// How far in front of the body a part stops, in metres. Further than an arm reaches when the body turns.
  static const _ahead = .52;

  /// The body turns about a line through the middle of the trunk, this far to the front in the model.
  static const _axis = .055;

  final BodyFigure figure;
  final Scene scene;
  final Node _root;

  /// The person is drawn twice when one looks inside: first only how near it is, then the skin itself.
  final FmatMaterial _skin, _hull;
  final Node _hullNode;
  final _nets = <BodyNetKind, _NetNode>{};
  final _out = <BodyPart, _PartNode>{};
  final camera = PerspectiveCamera(fovRadiansY: _lens, fovNear: .3, fovFar: 20);

  /// Reads the person first, so that the page shows a body as soon as it can. The rest follows with [more].
  static Future<BodyScene> load(BodyFigure figure) async {
    await Scene.initializeStaticResources();
    final (net, skin, hull) = await (
      _read(figure, BodyNetKind.person),
      loadFmatMaterial('assets/skin.fmat', package: _package),
      loadFmatMaterial('assets/skin.fmat', package: _package),
    ).wait;
    final w = net.window;
    for (final m in [skin, hull]) {
      m.parameters
        ..setVec4('window', Vector4(w[0], w[1], w[2], w[3]))
        ..setVec4('eyes', Vector4(w[4], w[5], 0, 0));
    }
    hull
      ..parameters.setFloat('hull', 1)
      ..renderOrder = -1;
    final scene = Scene()
      ..toneMapping = ToneMappingMode.linear
      // A phone that cannot keep up gets a softer picture first, not a slower one.
      ..renderQuality.adaptive = true
      ..renderQuality.minRenderScale = .7;
    final shape = _shape(net.points, net.corners, net.count), first = Node(name: 'hull', mesh: Mesh(shape, hull));
    final root = Node(name: 'body')
      ..add(first)
      ..add(Node(name: 'person', mesh: Mesh(shape, skin)));
    scene.add(root);
    return BodyScene._(figure, scene, root, skin, hull, first);
  }

  /// Reads one more net. The views that need it can be seen from then on.
  Future<void> more(BodyNetKind kind) async {
    if (kind == BodyNetKind.person || _nets.containsKey(kind)) return;
    final (net, clay) = await (_read(figure, kind), _clay()).wait;
    final shown = Uint32List.sublistView(net.corners, 0, net.shown);
    final node = Node(name: kind.name, mesh: Mesh(_shape(net.points, shown, net.count), clay))..visible = false;
    final heart = net.parts.where((p) => p.beats).firstOrNull;
    if (heart != null) _beating(clay, heart);
    _nets[kind] = _NetNode(net, node, clay, heart);
    _root.add(node);
  }

  bool holds(BodyNetKind kind) => _nets.containsKey(kind);
  bool has(BodyLayer layer) => layer.nets.every(holds);

  /// All parts of a view, for a list to choose from.
  List<BodyPart> parts(BodyLayer layer) =>
      layer.nets.isEmpty || !has(layer) ? const [] : _nets[layer.nets.first]!.net.parts;

  static Future<BodyNet> _read(BodyFigure figure, BodyNetKind kind) async {
    final file = await rootBundle.load('packages/$_package/assets/${figure.letter}_${kind.name}.body');
    return compute((ByteData f) => BodyNet.read(kind, f), file);
  }

  static Future<FmatMaterial> _clay() => loadFmatMaterial('assets/clay.fmat', package: _package);

  static UnskinnedGeometry _shape(Float32List points, Uint32List corners, int count) =>
      UnskinnedGeometry()..uploadVertexData(points, count, corners, indexType: gpu.IndexType.int32);

  static void _beating(FmatMaterial clay, BodyPart heart) {
    final m = heart.middle;
    clay.parameters.setVec4('middle', Vector4(m.x, m.y, m.z, heart.size.y / 2));
  }

  /// Where the feet stand on the page, for the shadow under them.
  ui.Rect floor = ui.Rect.zero;

  /// Metres in the body for one point of the page.
  double perPoint = .002;

  /// Puts everything where [m] says. [size] is the page, [top] the points its bar covers.
  void apply(BodyMotion m, ui.Size size, double top) {
    final turn = m.turn.value, about = Matrix3.rotationY(turn);
    _root
      ..rotation = Quaternion.axisAngle(Vector3(0, 1, 0), turn)
      ..position = about.transformed(Vector3(0, 0, -_axis));

    final free = math.max(size.height - top - m.covered.value, 60.0);
    perPoint = 2 * m.lookHalf.value / free;
    final halfPage = perPoint * size.height / 2;
    final middleOfFree =
        (top - m.covered.value) / 2 * perPoint; // below the middle of the page when a card covers its foot
    final eye = halfPage / math.tan(_lens / 2), y = m.lookAt.value + middleOfFree;
    camera
      ..position = Vector3(0, y, eye)
      ..target = Vector3(0, y, 0);
    floor = ui.Rect.fromCenter(
      center: ui.Offset(size.width / 2, size.height / 2 + y / perPoint),
      width: .74 / perPoint,
      height: .74 / perPoint * y / eye,
    );

    _views(m);
    _taken(m, about, eye, y, perPoint * size.width);
  }

  void _views(BodyMotion m) {
    final running = !m.sweep.atRest, tall = figure.tall, line = tall + .06 - (tall + .12) * m.sweep.value;
    Vector4 masks(BodyLayer l) => switch (l) {
      BodyLayer.skin => Vector4.zero(),
      BodyLayer.organs => Vector4(1, 0, 0, 0),
      BodyLayer.muscles => Vector4(0, 0, 1, 0),
      _ => Vector4(0, 1, 0, 0),
    };
    final quiet = m.quiet;
    for (final person in [_skin, _hull]) {
      person.parameters
        ..setVec4('over', masks(m.over))
        ..setVec4('under', masks(m.under))
        ..setVec4('line', Vector4(line, running ? 1 : 0, 0, 0))
        ..setFloat('quiet', quiet);
    }
    _hullNode.visible = m.over != BodyLayer.skin || m.under != BodyLayer.skin;

    for (final MapEntry(key: kind, value: net) in _nets.entries) {
      final over = m.over.nets.contains(kind), under = m.under.nets.contains(kind);
      net.node.visible = over || under;
      if (!net.node.visible) continue;
      final gone = Vector4.all(-1), lit = Vector4(-1, -1, 0, 0);
      var slot = 0;
      for (final MapEntry(key: part, value: s) in m.out.entries) {
        if (part.net != kind) continue;
        if (!part.comesOut) {
          if (part == m.shown || lit.z == 0) lit.setValues(part.id + .0, part.id + .0, s.value.clamp(0, 1), 0);
        } else if (slot < 4 && !part.hidden) {
          gone[slot] = part.id + .0;
          gone[slot + 1] = part.id + part.along + .0;
          slot += 2;
        }
      }
      net.clay.parameters
        ..setVec4('line', Vector4(line, over == under ? 0 : (over ? 1 : -1), 0, 0))
        ..setVec4('gone', gone)
        ..setVec4('lit', lit)
        ..setFloat('quiet', quiet);
      if (net.heart case final heart?) _beat(net.clay, heart, m);
    }
  }

  void _beat(FmatMaterial clay, BodyPart heart, BodyMotion m) =>
      clay.parameters.setVec4('beat', Vector4(m.beat.upper * .07, m.beat.lower * .085, heart.id + .0, 0));

  /// The parts that are out, or on their way.
  void _taken(BodyMotion m, Matrix3 about, double eye, double y, double wide) {
    _out.removeWhere((part, node) {
      if (m.out.containsKey(part)) return false;
      scene.remove(node.holder);
      return true;
    });
    for (final MapEntry(key: part, value: s) in m.out.entries) {
      if (!part.comesOut) continue;
      final node = _out[part] ?? _take(part);
      if (node == null) continue;
      final out = s.value, mid = part.middle, size = part.size, at = about.transformed(mid - Vector3(0, 0, _axis));
      final nearer = (eye - _ahead) / eye;
      // It turns, so it needs room for its depth too.
      final broad = math.sqrt(size.x * size.x + size.z * size.z);
      final fits = math.min(2 * m.lookHalf.value * .74 / size.y, wide * .74 / broad) * nearer;
      final scale = 1 + (fits - 1) * out;
      final to = Vector3(0, m.lookAt.value + (y - m.lookAt.value) * (1 - nearer), _ahead);
      node.holder
        ..scale = Vector3.all(scale)
        ..rotation = _root.rotation
        ..position = at + (to - at) * out - about.transformed(mid * scale);
      node.clay.parameters.setFloat('placed', (1 - out).clamp(0, 1));
      if (part.beats) _beat(node.clay, part, m);
    }
  }

  /// A part gets a net of its own when it is taken out. Its material comes from the store, so it is there with the next picture.
  _PartNode? _take(BodyPart part) {
    final net = _nets[part.net], clay = _spare;
    if (net == null || clay == null) return null;
    _spare = null;
    unawaited(_stock());
    final (points, corners) = net.net.alone(part);
    if (part.beats) _beating(clay, part);
    final holder = Node(name: part.name, mesh: Mesh(_shape(points, corners, points.length ~/ BodyNet.wide), clay));
    scene.add(holder);
    return _out[part] = _PartNode(holder, clay);
  }

  FmatMaterial? _spare;
  Future<void> _stock() async => _spare ??= await _clay();

  /// Everything a tap may ask for has to be ready before it comes.
  Future<void> prepare() => _stock();

  /// The part under a finger. A finger is wide, so it also feels a little round the point it touches.
  BodyPart? partAt(ui.Offset point, ui.Size size, BodyMotion m) {
    final back = Matrix3.rotationY(-m.turn.value);
    BodyPart? at(ui.Offset p) {
      final ray = camera.screenPointToRay(Vector2(p.dx, p.dy), Size2D(size.width, size.height));
      final from = back.transformed(ray.origin) + Vector3(0, 0, _axis), way = back.transformed(ray.direction);
      (BodyPart, double)? best;
      for (final kind in m.layer.nets) {
        final hit = _nets[kind]?.net.meet(from, way);
        if (hit != null && hit.$2 < (best?.$2 ?? double.infinity)) best = hit;
      }
      return best?.$1;
    }

    for (final reach in [0.0, 9.0, 18.0]) {
      for (var i = 0; i < (reach == 0 ? 1 : 8); i++) {
        final found = at(point + ui.Offset.fromDirection(i * math.pi / 4, reach));
        if (found != null) return found;
      }
    }
    return null;
  }
}

class _NetNode {
  _NetNode(this.net, this.node, this.clay, this.heart);
  final BodyNet net;
  final Node node;
  final FmatMaterial clay;
  final BodyPart? heart;
}

class _PartNode {
  _PartNode(this.holder, this.clay);
  final Node holder;
  final FmatMaterial clay;
}
