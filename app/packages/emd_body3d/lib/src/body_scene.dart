import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import 'body_motion.dart';
import 'body_part.dart';

/// The model in the engine. It holds no state of its own: every picture is drawn from what [BodyMotion] says.
class BodyScene {
  BodyScene._(this._root, this.scene, this._skin, this._parts, this._axis);

  static const _package = 'emd_body3d';

  /// A long lens: the body keeps its proportions, nothing near the eye grows large.
  static const _lens = 22 * math.pi / 180;

  /// How far in front of the body a part stops, in metres. Further than an arm reaches when the body turns.
  static const _ahead = .52;

  final Scene scene;
  final Node _root;
  final FmatMaterial _skin;
  final Map<BodyPart, _PartNode> _parts;

  /// The body turns about a line through the middle of the trunk, this far to the front in the model.
  final double _axis;
  final camera = PerspectiveCamera(fovRadiansY: _lens, fovNear: .5, fovFar: 20);

  static Future<BodyScene> load(BodyFigure figure) async {
    await Scene.initializeStaticResources();
    final model = await loadScene(figure.asset, package: _package);
    Future<FmatMaterial> clay() => loadFmatMaterial('assets/clay.fmat', package: _package);
    final skin = await loadFmatMaterial('assets/skin.fmat', package: _package);
    final scene = Scene()
      ..toneMapping = ToneMappingMode.linear
      // A phone that cannot keep up gets a softer picture first, not a slower one.
      ..renderQuality.adaptive = true
      ..renderQuality.minRenderScale = .7;

    Node take(String name) => model.getChildByName(name)!..detach();
    final figureNode = take('figure'), limbs = take('limbs');
    final trunk = figureNode.combinedLocalBounds!, axis = (trunk.min.z + trunk.max.z) / 2;
    final root = Node(name: 'body');
    void wear(Node node, Material material) {
      for (final p in node.mesh!.primitives) {
        p.material = material;
      }
    }

    wear(figureNode, skin);
    final skinned = await clay();
    skinned.parameters
      ..setFloat('placed', 0)
      ..setFloat('figure', 1);
    wear(limbs, skinned);
    final still = await clay();
    for (final name in ['vessels', 'pancreas', 'spleen']) {
      final node = take(name);
      wear(node, still);
      root.add(node);
    }
    root
      ..add(limbs)
      ..add(figureNode);
    final parts = <BodyPart, _PartNode>{};
    for (final part in BodyPart.values) {
      final holder = Node(name: part.name), material = await clay();
      Aabb3? box;
      for (final name in part.meshes) {
        final node = take(name);
        wear(node, material);
        holder.add(node);
        final b = node.combinedLocalBounds!;
        box = box == null ? Aabb3.copy(b) : (box..hull(b));
      }
      final low = box!.min, high = box.max;
      if (part == BodyPart.heart) {
        material.parameters.setVec4(
          'middle',
          Vector4((low.x + high.x) / 2, (low.y + high.y) / 2, (low.z + high.z) / 2, (high.y - low.y) / 2),
        );
      }
      parts[part] = _PartNode(holder, material, box.center, high - low);
      scene.add(holder);
    }
    final heart = parts[BodyPart.heart]!.middle;
    skin.parameters.setVec4('from', Vector4(heart.x, heart.y, heart.z, .62));
    scene.add(root);
    return BodyScene._(root, scene, skin, parts, axis).._rest = still;
  }

  late final FmatMaterial _rest;

  /// Where the feet stand on the page, for the shadow under them.
  ui.Rect floor = ui.Rect.zero;

  Map<BodyPart, double> get heights => {for (final e in _parts.entries) e.key: e.value.middle.y};

  /// Puts everything where [m] says. [size] is the page, [top] the points its bar covers.
  void apply(BodyMotion m, ui.Size size, double top) {
    final turn = m.turn.value, about = Matrix3.rotationY(turn);
    _root
      ..rotation = Quaternion.axisAngle(Vector3(0, 1, 0), turn)
      ..position = about.transformed(Vector3(0, 0, -_axis));
    _skin.parameters.setFloat('open', m.open.value.clamp(0, 1));

    final free = math.max(size.height - top - m.covered.value, 60.0);
    final perPoint = 2 * m.lookHalf.value / free, halfPage = perPoint * size.height / 2;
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

    final wide = perPoint * size.width;
    for (final MapEntry(key: part, value: node) in _parts.entries) {
      final out = m.out[part]!.value, at = about.transformed(node.middle - Vector3(0, 0, _axis));
      if (out == 0) {
        node.holder
          ..scale = Vector3.all(1)
          ..rotation = _root.rotation
          ..position = _root.position;
      } else {
        final nearer = (eye - _ahead) / eye;
        final fits = math.min(2 * m.lookHalf.value * .80 / node.size.y, wide * .68 / node.size.x) * nearer;
        final scale = 1 + (fits - 1) * out;
        final to = Vector3(0, m.lookAt.value + (y - m.lookAt.value) * (1 - nearer), _ahead);
        final place = at + (to - at) * out;
        node.holder
          ..scale = Vector3.all(scale)
          ..rotation = _root.rotation
          ..position = place - about.transformed(node.middle * scale);
      }
      node.material.parameters
        ..setFloat('placed', (1 - out).clamp(0, 1))
        ..setFloat('quiet', m.quiet(part));
    }
    _rest.parameters.setFloat('quiet', m.quiet(null));
    _parts[BodyPart.heart]!.material.parameters.setVec4('beat', Vector4(m.beat.upper * .07, m.beat.lower * .085, 0, 0));
  }

  /// The part under a finger. A finger is wide, so it also feels a little round the point it touches.
  BodyPart? partAt(ui.Offset point, ui.Size size) {
    BodyPart? at(ui.Offset p) {
      final ray = camera.screenPointToRay(Vector2(p.dx, p.dy), Size2D(size.width, size.height));
      var node = scene.raycast(ray, where: (n) => _parts.values.any((x) => x.holder.children.contains(n)))?.node;
      while (node != null) {
        for (final e in _parts.entries) {
          if (identical(e.value.holder, node)) return e.key;
        }
        node = node.parent;
      }
      return null;
    }

    for (final reach in [0.0, 12.0, 24.0]) {
      for (var i = 0; i < (reach == 0 ? 1 : 8); i++) {
        final found = at(point + ui.Offset.fromDirection(i * math.pi / 4, reach));
        if (found != null) return found;
      }
    }
    return null;
  }
}

class _PartNode {
  _PartNode(this.holder, this.material, this.middle, this.size);
  final Node holder;
  final FmatMaterial material;

  /// In the model: metres, from the floor and from the middle line.
  final Vector3 middle, size;
}
