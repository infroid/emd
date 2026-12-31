import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_scene/gpu.dart' as gpu;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import 'body_motion.dart';
import 'body_net.dart';
import 'body_part.dart';

const _package = 'emd_body3d';

Future<FmatMaterial> _paint(String name) => loadFmatMaterial('assets/$name.fmat', package: _package);

Future<BodyNet> _read(BodyNetKind kind, String name, {bool mirrored = false}) async {
  final file = await rootBundle.load('packages/$_package/assets/$name.body');
  return compute((ByteData f) => BodyNet.read(kind, f, mirrored: mirrored), file);
}

UnskinnedGeometry _shape(Float32List points, Uint32List corners) =>
    UnskinnedGeometry()
      ..uploadVertexData(points, points.length ~/ BodyNet.wide, corners, indexType: gpu.IndexType.int32);

/// Where a heart is, so that it draws together round its own middle.
void _beating(FmatMaterial paint, BodyPart heart) =>
    paint.parameters.setVec4('middle', Vector4(heart.middle.x, heart.middle.y, heart.middle.z, heart.size.y / 2));

void _beat(FmatMaterial paint, BodyPart heart, BodyMotion m) =>
    paint.parameters.setVec4('beat', Vector4(m.beat.upper * .07, m.beat.lower * .085, heart.id + .0, 0));

double _soft(double from, double to, double x) {
  final t = ((x - from) / (to - from)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// The model in the engine. It holds no state of its own: every picture is drawn from what [BodyMotion] says.
class BodyScene {
  BodyScene._(this.figure, this.scene, this._root, this._person, this._neck);

  /// A long lens: the body keeps its proportions, nothing near the eye grows large.
  static const _lens = 22 * math.pi / 180;

  /// How far in front of the body a part stops, in metres. Further than an arm reaches when the body turns.
  static const _ahead = .52;

  final BodyFigure figure;
  final Scene scene;
  final Node _root;
  final FmatMaterial _person;
  final double _neck;

  /// The glass body: its far side, which is drawn behind everything, and its near side.
  (Node, FmatMaterial, FmatMaterial)? _glass;
  final _nets = <BodyNetKind, _NetNode>{};
  final _out = <BodyPart, _PartNode>{};
  final _truths = <BodyPart, _Truth>{};
  final camera = PerspectiveCamera(fovRadiansY: _lens, fovNear: .3, fovFar: 20);

  /// Called when something has been read that somebody waits for.
  VoidCallback? onRead;

  /// Reads the person first, so that the page shows a body as soon as it can. The rest follows with [more].
  static Future<BodyScene> load(BodyFigure figure) async {
    await Scene.initializeStaticResources();
    final (net, person, picture) = await (
      _read(BodyNetKind.person, '${figure.letter}_person'),
      _paint('person'),
      Texture2D.fromAsset('packages/$_package/assets/${figure.letter}_person.webp'),
    ).wait;
    person.parameters.setTextureSource('picture', picture);
    final scene = Scene()
      ..toneMapping = ToneMappingMode.linear
      // A phone that cannot keep up gets a softer picture first, not a slower one.
      ..renderQuality.adaptive = true
      ..renderQuality.minRenderScale = .7;
    final root = Node(name: 'body')..add(Node(name: 'person', mesh: Mesh(_shape(net.points, net.corners), person)));
    scene.add(root);
    return BodyScene._(figure, scene, root, person, net.window.first);
  }

  /// Reads one more net. The views that need it can be seen from then on.
  Future<void> more(BodyNetKind kind) async {
    if (holds(kind)) return;
    if (kind == BodyNetKind.glass) return _blow();
    final (net, clay) = await (_read(kind, '${figure.letter}_${kind.name}'), _paint('clay')).wait;
    clay.parameters.setFloat('roof', _neck + .005);
    final shown = Uint32List.sublistView(net.corners, 0, net.shown);
    final node = Node(name: kind.name, mesh: Mesh(_shape(net.points, shown), clay))..visible = false;
    final heart = net.parts.where((p) => p.beats).firstOrNull;
    if (heart != null) _beating(clay, heart);
    _nets[kind] = _NetNode(net, node, clay, heart);
    _root.add(node);
  }

  Future<void> _blow() async {
    final (net, far, near) = await (
      _read(BodyNetKind.glass, '${figure.letter}_glass'),
      _paint('glass_far'),
      _paint('glass'),
    ).wait;
    far.renderOrder = -2;
    near.renderOrder = -1;
    final shape = _shape(net.points, net.corners);
    final glass = Node(name: 'glass')
      ..add(Node(name: 'far', mesh: Mesh(shape, far)))
      ..add(Node(name: 'near', mesh: Mesh(shape, near)))
      ..visible = false;
    _root.add(glass);
    _glass = (glass, far, near);
  }

  bool holds(BodyNetKind kind) => switch (kind) {
    BodyNetKind.person => true,
    BodyNetKind.glass => _glass != null,
    _ => _nets.containsKey(kind),
  };
  bool has(BodyLayer layer) => layer.needs.every(holds);

  /// All parts of a view, for a list to choose from.
  List<BodyPart> parts(BodyLayer layer) =>
      layer.nets.isEmpty || !has(layer) ? const [] : _nets[layer.nets.first]!.net.parts;

  /// Where the feet stand on the page, for the shadow under them, and how much of it one sees.
  ui.Rect floor = ui.Rect.zero;
  double shadow = 1;

  /// Metres in the body for one point of the page.
  double perPoint = .002;

  /// The colour of the page. What goes away goes into it.
  set page(ui.Color c) {
    double light(double x) => x <= .04045 ? x / 12.92 : math.pow((x + .055) / 1.055, 2.4).toDouble();
    _page = Vector3(light(c.r), light(c.g), light(c.b));
  }

  Vector3 _page = Vector3.all(.8);

  /// Puts everything where [m] says. [size] is the page, [top] the points its bar covers.
  void apply(BodyMotion m, ui.Size size, double top) {
    _root.rotation = Quaternion.axisAngle(Vector3(0, 1, 0), m.turn.value);
    final free = math.max(size.height - top - m.covered.value, 60.0);
    perPoint = 2 * m.seenHalf / free;
    final halfPage = perPoint * size.height / 2;
    // Below the middle of the page when a card covers its foot.
    final eye = halfPage / math.tan(_lens / 2), y = m.seenAt + (top - m.covered.value) / 2 * perPoint;
    camera
      ..position = Vector3(0, y, eye)
      ..target = Vector3(0, y, 0);
    floor = ui.Rect.fromCenter(
      center: ui.Offset(size.width / 2, size.height / 2 + y / perPoint),
      width: .74 / perPoint,
      height: .74 / perPoint * y / eye,
    );
    shadow = 1 - _soft(0, .5, m.alone.value);
    _views(m);
    _taken(m, eye, y, perPoint * size.width);
  }

  void _views(BodyMotion m) {
    final running = !m.sweep.atRest, tall = figure.tall, line = tall + .06 - (tall + .12) * m.sweep.value;
    final over = m.over != BodyLayer.skin, under = m.under != BodyLayer.skin, gone = _soft(.05, .55, m.alone.value);
    double side(bool a, bool b) => a == b ? 0 : (a ? 1 : -1);
    _person.parameters
      ..setVec4('line', Vector4(line, running ? 1 : 0, gone, _neck))
      ..setVec4('inside', Vector4(over ? 1 : 0, under ? 1 : 0, 0, 0));
    if (_glass case (final node, final far, final near)?) {
      node.visible = (over || under) && gone < 1;
      for (final glass in [far, near]) {
        glass.parameters.setVec4('line', Vector4(line, side(over, under), 1 - gone, _neck + .03));
      }
    }
    for (final MapEntry(key: kind, value: net) in _nets.entries) {
      final over = m.over.nets.contains(kind), under = m.under.nets.contains(kind);
      net.node.visible = (over || under) && gone < 1;
      if (!net.node.visible) continue;
      final holes = Vector4.all(-1);
      var slot = 0;
      for (final part in m.out.keys) {
        if (part.net != kind || part.hidden || slot > 2 || !_out.containsKey(part)) continue;
        holes[slot++] = part.id + .0;
        holes[slot++] = part.id + part.along + .0;
      }
      net.clay.parameters
        ..setVec4('line', Vector4(line, side(over, under), 0, 0))
        ..setVec4('gone', holes)
        ..setVec4('page', Vector4(_page.x, _page.y, _page.z, gone));
      if (net.heart case final heart?) _beat(net.clay, heart, m);
    }
  }

  /// The parts that are out, or on their way.
  void _taken(BodyMotion m, double eye, double y, double wide) {
    _out.removeWhere((part, node) {
      if (m.out.containsKey(part)) return false;
      scene.remove(node.holder);
      return true;
    });
    for (final MapEntry(key: part, value: s) in m.out.entries) {
      final node = _out[part] ?? _take(part);
      if (node == null) continue;
      // The head goes first, then what was in it comes.
      final way = part.box.min.y > _neck - .02 ? math.max(0.0, (s.value - .3) / .7) : s.value;
      final (goal, size) = part.room ?? (part.middle, part.size);
      final rotation = _root.rotation * part.stand(way);
      final mid = part.middle + (goal - part.middle) * way, back = rotation.asRotationMatrix();
      final at = _root.rotation.asRotationMatrix().transformed(part.middle);
      final nearer = (eye * m.near.value - _ahead) / (eye * m.near.value);
      // It turns, so it needs room for its depth too.
      final broad = math.sqrt(size.x * size.x + size.z * size.z);
      final fits = math.min(2 * m.lookHalf.value * .74 / size.y, wide * m.near.value * .74 / broad) * nearer;
      final scale = 1 + (fits - 1) * way;
      final to = Vector3(0, m.lookAt.value + (y - m.seenAt) * (1 - nearer), _ahead), now = at + (to - at) * way;
      node.holder
        ..scale = Vector3.all(scale)
        ..rotation = rotation
        ..position = now - back.transformed(mid * scale);
      node.clay.parameters.setFloat('placed', (1 - way).clamp(0, 1));
      if (part.beats) _beat(node.clay, part, m);
      _reveal(m, part, node, now.y, size.y * scale / 2);
    }
  }

  /// The line of light that turns a part from its simple form into the true one: over it stands the true one, under it the simple one.
  void _reveal(BodyMotion m, BodyPart part, _PartNode node, double y, double half) {
    final t = m.truth[part]?.value ?? 0, truth = _truths[part], running = t > 0 && t < 1;
    final line = Vector4(y + (half * 1.08 + .012) * (1 - 2 * t), running ? 1 : 0, 0, 0);
    node.simple.visible = t < 1;
    node.clay.parameters.setVec4('truth', line);
    if (truth == null) return;
    if (truth.node.parent != node.holder) node.holder.add(truth.node);
    truth.node.visible = t > 0;
    if (t == 0) return;
    final back = Matrix4.inverted(node.holder.localTransform.multiplied(part.lies ?? Matrix4.identity()));
    truth.tissue.parameters
      ..setVec4('line', line)
      ..setVec4('across', back.getRow(0) * 1000)
      ..setVec4('upright', back.getRow(1) * 1000)
      ..setVec4('deep', back.getRow(2) * 1000);
    if (part.beats) _beat(truth.tissue, part, m);
  }

  /// A part gets a net of its own when it is taken out. Its paint comes from the store, so it is there with the next picture.
  _PartNode? _take(BodyPart part) {
    final net = _nets[part.net], clay = _spare;
    if (net == null || clay == null) return null;
    _spare = null;
    unawaited(_stock());
    unawaited(_learn(part));
    final (points, corners) = net.net.alone(part);
    if (part.beats) _beating(clay, part);
    final simple = Node(name: 'simple', mesh: Mesh(_shape(points, corners), clay));
    final holder = Node(name: part.name)..add(simple);
    scene.add(holder);
    return _out[part] = _PartNode(holder, simple, clay);
  }

  bool knows(BodyPart part) => _truths.containsKey(part);

  /// Reads the true form of a part. The last few are kept, for who looks at the same ones again.
  Future<void> _learn(BodyPart part) async {
    final name = part.truth;
    if (name == null || knows(part)) return;
    final (net, tissue) = await (_read(part.net, 'true/$name', mirrored: part.mirrored), _paint('tissue')).wait;
    for (final old in _truths.keys.where((p) => !_out.containsKey(p)).take(math.max(0, _truths.length - 3)).toList()) {
      _truths.remove(old);
    }
    if (part.beats) _beating(tissue, net.parts.first);
    final node = Node(name: 'true', mesh: Mesh(_shape(net.points, net.corners), tissue))
      ..localTransform = part.lies ?? Matrix4.identity()
      ..visible = false;
    _truths[part] = _Truth(node, tissue);
    onRead?.call();
  }

  FmatMaterial? _spare;
  Future<void> _stock() async => _spare ??= await _paint('clay');

  /// Everything a tap may ask for has to be ready before it comes.
  Future<void> prepare() => _stock();

  /// The part under a finger. A finger is wide, so it also feels a little round the point it touches. While a part is alone on the page there
  /// is only that one to touch.
  BodyPart? partAt(ui.Offset point, ui.Size size, BodyMotion m) {
    if (m.shown case final part?) return _touches(part, point, size) ? part : null;
    final back = Matrix3.rotationY(-m.turn.value);
    BodyPart? at(ui.Offset p) {
      final ray = camera.screenPointToRay(Vector2(p.dx, p.dy), Size2D(size.width, size.height));
      final from = back.transformed(ray.origin), way = back.transformed(ray.direction);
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

  /// Where a place of the body stands on the page now. [at] is a point in its box: 0 the middle, 1 its left, its foot or its front.
  ui.Offset onPage(BodyPart part, ui.Size size, BodyMotion m, [Vector3? at]) {
    final p = part.middle.clone();
    if (at != null) p.add(Vector3(at.x * part.size.x, -at.y * part.size.y, at.z * part.size.z) * .5);
    final there = _root.rotation.asRotationMatrix().transformed(p), eye = camera.position;
    final perPoint = this.perPoint * (eye.z - there.z) / eye.z;
    return ui.Offset(size.width / 2 + there.x / perPoint, size.height / 2 - (there.y - eye.y) / perPoint);
  }

  /// Whether a finger lies on the part that is out, or close to it.
  bool _touches(BodyPart part, ui.Offset point, ui.Size size) {
    final holder = _out[part]?.holder;
    if (holder == null) return true;
    final (goal, box) = part.room ?? (part.middle, part.size);
    final middle = holder.localTransform.transformed3(goal), eye = camera.position;
    final perPoint = this.perPoint * (eye.z - middle.z) / eye.z, s = holder.scale.x;
    final x = (point.dx - size.width / 2) * perPoint, y = eye.y - (point.dy - size.height / 2) * perPoint - middle.y;
    final broad = math.max(box.x, box.z) * s / 2 + .02;
    return x.abs() < broad && y.abs() < box.y * s / 2 + .02;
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
  _PartNode(this.holder, this.simple, this.clay);
  final Node holder, simple;
  final FmatMaterial clay;
}

class _Truth {
  _Truth(this.node, this.tissue);
  final Node node;
  final FmatMaterial tissue;
}
