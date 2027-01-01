import 'package:emd_body3d/emd_body3d.dart' as body;
import 'package:emd_body3d/emd_body3d.dart' show BodyLayer, BodyNetKind, BodyPlace;
import 'package:emd_data/emd_data.dart';
import 'package:flutter/widgets.dart' show Alignment;

/// Something one can touch in the 3D body. A [BodyPart] of the records is wider: "Digestion" has values, the small bowel has a shape.
typedef Piece = body.BodyPart;

/// Where each part of the records is shown in the 3D body. For a clinician to confirm.
const bodyPlaces = <BodyPartId, BodyPlace>{
  BodyPartId.brain: BodyPlace(BodyLayer.organs, 'Brain'),
  BodyPartId.vision: BodyPlace(BodyLayer.organs, 'Eyes'),
  BodyPartId.hearing: BodyPlace(BodyLayer.organs, 'Ears'),
  BodyPartId.smell: BodyPlace(BodyLayer.organs, 'Inside of the nose'),
  BodyPartId.taste: BodyPlace(BodyLayer.organs, 'Tongue'),
  BodyPartId.larynx: BodyPlace(BodyLayer.organs, 'Voice box'),
  BodyPartId.hormones: BodyPlace(BodyLayer.organs, 'Thyroid'),
  BodyPartId.lungs: BodyPlace(BodyLayer.organs, 'Lungs'),
  BodyPartId.heart: BodyPlace(BodyLayer.organs, 'Heart'),
  BodyPartId.liver: BodyPlace(BodyLayer.organs, 'Liver'),
  BodyPartId.gallbladder: BodyPlace(BodyLayer.organs, 'Gallbladder'),
  BodyPartId.stomach: BodyPlace(BodyLayer.organs, 'Stomach'),
  BodyPartId.metabolism: BodyPlace(BodyLayer.organs, 'Pancreas'),
  BodyPartId.kidneys: BodyPlace(BodyLayer.organs, 'Kidneys'),
  BodyPartId.digestion: BodyPlace(BodyLayer.organs, 'Small bowel'),
  BodyPartId.mouth: BodyPlace(BodyLayer.bones, 'Jaw'),
  BodyPartId.skeleton: BodyPlace(BodyLayer.bones, 'Thigh bone', 'Left'),
  BodyPartId.joints: BodyPlace(BodyLayer.bones, 'Kneecap', 'Left'),
  BodyPartId.muscles: BodyPlace(BodyLayer.muscles, 'Biceps', 'Left'),
  BodyPartId.circulation: BodyPlace(BodyLayer.vessels, 'Heart'),
  BodyPartId.arteries: BodyPlace(BodyLayer.vessels, 'Main artery'),
  BodyPartId.nerves: BodyPlace(BodyLayer.nerves, 'Spinal cord'),
  BodyPartId.immuneSystem: BodyPlace(BodyLayer.lymph, 'Spleen'),
};

/// Where on a part its dot stands: not between two lungs, but on one of them.
Alignment dotOn(BodyPartId id) => switch (id) {
  BodyPartId.brain => const Alignment(0, -.35),
  BodyPartId.lungs => const Alignment(-.55, -.1),
  BodyPartId.vision || BodyPartId.hearing => const Alignment(-.95, 0),
  BodyPartId.liver => const Alignment(-.4, 0),
  BodyPartId.kidneys => const Alignment(-.7, 0),
  BodyPartId.stomach => const Alignment(.4, 0),
  _ => Alignment.center,
};

/// The way back: which part of the records a touched piece belongs to. The first word that its name holds decides. For a clinician to confirm.
const _byName = {
  'heart': BodyPartId.heart,
  'brain': BodyPartId.brain,
  'eye': BodyPartId.vision,
  'tear ': BodyPartId.vision,
  'ear': BodyPartId.hearing,
  'nose': BodyPartId.smell,
  'tongue': BodyPartId.taste,
  'voice box': BodyPartId.larynx,
  'vocal cords': BodyPartId.larynx,
  'lung': BodyPartId.lungs,
  'windpipe': BodyPartId.lungs,
  'gallbladder': BodyPartId.gallbladder,
  'bile': BodyPartId.gallbladder,
  'liver': BodyPartId.liver,
  'stomach': BodyPartId.stomach,
  'pancreas': BodyPartId.metabolism,
  'kidney': BodyPartId.kidneys,
  'urine pipe': BodyPartId.kidneys,
  'bowel': BodyPartId.digestion,
  'appendix': BodyPartId.digestion,
  'back passage': BodyPartId.digestion,
  'food pipe': BodyPartId.digestion,
  'thyroid': BodyPartId.hormones,
  'adrenal': BodyPartId.hormones,
  'pituitary': BodyPartId.hormones,
  'small neck glands': BodyPartId.hormones,
  'spleen': BodyPartId.immuneSystem,
  'thymus': BodyPartId.immuneSystem,
  'tonsils': BodyPartId.immuneSystem,
  'bone marrow': BodyPartId.immuneSystem,
  'teeth': BodyPartId.mouth,
  'tooth': BodyPartId.mouth,
  'jaw joint': BodyPartId.joints,
  'jaw': BodyPartId.mouth,
  'mouth and': BodyPartId.mouth,
  'knee cushions': BodyPartId.joints,
  'knee ligaments': BodyPartId.joints,
  'kneecap': BodyPartId.joints,
  'joint': BodyPartId.joints,
  'gliding sac': BodyPartId.joints,
  'socket lip': BodyPartId.joints,
  'spine disks': BodyPartId.joints,
};

/// Null for what no part of the records speaks of, such as the bladder.
BodyPartId? healthOf(BodyNetKind kind, String name) {
  final words = ' ${name.toLowerCase()} ';
  // "ear" is not in "heart" or "tear", so a word has to begin where the name says it.
  BodyPartId? named() => [
    for (final MapEntry(key: word, value: id) in _byName.entries)
      if (words.contains(' $word')) id,
  ].firstOrNull;
  return switch (kind) {
    BodyNetKind.organs => named(),
    BodyNetKind.bones => named() == BodyPartId.joints || named() == BodyPartId.mouth ? named() : BodyPartId.skeleton,
    BodyNetKind.muscles => BodyPartId.muscles,
    BodyNetKind.vessels => switch (name) {
      'Heart' => BodyPartId.heart,
      _ => words.contains(' arter') ? BodyPartId.arteries : BodyPartId.circulation,
    },
    BodyNetKind.nerves => name == 'Brain' ? BodyPartId.brain : BodyPartId.nerves,
    BodyNetKind.lymph => BodyPartId.immuneSystem,
    BodyNetKind.person || BodyNetKind.glass => null,
  };
}
