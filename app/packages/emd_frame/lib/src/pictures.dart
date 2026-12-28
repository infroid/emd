import 'dart:math' as math;

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';

/// Which of our objects stands for a thing of the data. One object, one meaning, in both apps.

/// A person or a place by its name. The people of the samples get one of our busts, where the real app will show their own photo: with a
/// real server a person has none, and `EmdAvatar` shows the first letters.
Obj? pictureOf(String name) => (usesMock ? _face(name) : null) ?? _place(name);

/// "Dr. Amita Rao" is AR.
String initialsOf(String name) {
  final words = name.replaceFirst('Dr. ', '').split(' ').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '';
  return (words.first[0] + (words.length > 1 ? words.last[0] : '')).toUpperCase();
}

Obj medicineObj(MedicineForm form) => switch (form) {
  MedicineForm.tablet => Obj.tablet,
  MedicineForm.capsule => Obj.capsule,
  MedicineForm.syrup || MedicineForm.suspension => Obj.syrup,
  MedicineForm.lozenge => Obj.lozenge,
  MedicineForm.sublingual => Obj.tongue,
  MedicineForm.nasalSpray => Obj.nose,
  MedicineForm.eyeDrops => Obj.eyedrop,
  MedicineForm.earDrops => Obj.ear,
  MedicineForm.suppository => Obj.suppository,
  MedicineForm.cream => Obj.cream,
  MedicineForm.ointment => Obj.ointment,
  MedicineForm.gel => Obj.gel,
  MedicineForm.patch => Obj.patch,
  MedicineForm.inhaler => Obj.inhaler,
  MedicineForm.nebulizer => Obj.nebulizer,
  MedicineForm.injection => Obj.injection,
  MedicineForm.ivDrip => Obj.iv,
};

/// By the id the server uses, such as `general_medicine`.
Obj specialityObj(String id) => switch (id) {
  'dentistry' => Obj.jaw,
  'dermatology' => Obj.cream,
  'pediatrics' => Obj.teddy,
  'cardiology' => Obj.heart,
  'orthopedics' => Obj.bone,
  'ent' => Obj.ear,
  'ophthalmology' => Obj.eye,
  'psychiatry' => Obj.smile,
  'gastroenterology' => Obj.stomach,
  'pulmonology' => Obj.lungs,
  'neurology' => Obj.brain,
  'endocrinology' => Obj.dopamine,
  'nutrition' => Obj.calorie,
  'physiotherapy' => Obj.muscle,
  'general_surgery' => Obj.surgeon,
  'nephrology' => Obj.kidney,
  'allergy' => Obj.allergy,
  'rheumatology' => Obj.joint,
  'hepatology' => Obj.liver,
  'oncology' => Obj.cell,
  'hematology' => Obj.blood,
  'immunology' => Obj.lymph,
  'radiology' => Obj.xray,
  'pathology' => Obj.lab,
  'anaesthesiology' => Obj.injection,
  'vascular' => Obj.artery,
  'neurosurgery' => Obj.neuron,
  'speech_therapy' => Obj.larynx,
  'geriatrics' => Obj.care,
  'emergency' => Obj.ambulance,
  'pharmacy' => Obj.shop,
  _ => Obj.doctor,
};

/// The part of the body map with this id.
Obj bodyPartObj(BodyPartId id) => switch (id) {
  BodyPartId.brain => Obj.brain,
  BodyPartId.heart => Obj.heart,
  BodyPartId.lungs => Obj.lungs,
  BodyPartId.liver => Obj.liver,
  BodyPartId.digestion => Obj.gut,
  BodyPartId.kidneys => Obj.kidney,
  BodyPartId.vision => Obj.eye,
  BodyPartId.nerves => Obj.neuron,
  BodyPartId.circulation => Obj.blood,
  BodyPartId.skeleton => Obj.skeleton,
  BodyPartId.immuneSystem => Obj.lymph,
  BodyPartId.hearing => Obj.ear,
  BodyPartId.stomach => Obj.stomach,
  BodyPartId.gallbladder => Obj.gallbladder,
  BodyPartId.hormones => Obj.dopamine,
  BodyPartId.smell => Obj.nose,
  BodyPartId.taste => Obj.tongue,
  BodyPartId.metabolism => Obj.cell,
  BodyPartId.muscles => Obj.muscle,
  BodyPartId.arteries => Obj.artery,
  BodyPartId.joints => Obj.joint,
  BodyPartId.larynx => Obj.larynx,
  BodyPartId.mouth => Obj.jaw,
};

/// What stands for a topic of tracking.
Obj topicObj(Topic topic) => switch (topic) {
  Topic.glucose => Obj.glucose,
  Topic.checks => Obj.calendar,
  Topic.heart => Obj.heart,
  Topic.sleep => Obj.moon,
  Topic.move => Obj.shoe,
  Topic.body => Obj.scale,
  Topic.food => Obj.calorie,
  Topic.mind => Obj.brain,
  Topic.breath => Obj.lungs,
  Topic.medicines => Obj.pillbottle,
  Topic.labs => Obj.lab,
  Topic.symptoms => Obj.dizzy,
  Topic.cycle => Obj.calendar,
};

/// What stands for one measure. One without a picture of its own has that of its topic.
Obj measureObj(Measure m) => switch (m.id) {
  'bp' => Obj.cuff,
  'temp' => Obj.thermometer,
  'steps' || 'activeMinutes' || 'footCheck' => Obj.shoe,
  'oxygen' || 'breaths' || 'peakFlow' => Obj.lungs,
  'ecg' || 'hrv' => Obj.heartmonitor,
  'eyeCheck' => Obj.eye,
  'dentist' => Obj.jaw,
  'fluShot' => Obj.injection,
  'haemoglobin' => Obj.blood,
  'hba1c' || 'ldl' || 'creatinine' || 'tsh' || 'vitaminD' || 'b12' => Obj.lab,
  'appetite' => Obj.stomach,
  'water' => Obj.water,
  'mood' => Obj.smile,
  'energy' => Obj.sun,
  'stress' || 'headache' => Obj.dizzy,
  'pain' => Obj.sad,
  _ => topicObj(m.topic),
};

const _faces = {
  'Aarav Patel': Obj.faceAarav,
  'Aanya Patel': Obj.faceAanya,
  'Raj Patel': Obj.faceRaj,
  'Meera Patel': Obj.faceAsha,
  'Ira Patel': Obj.faceIra,
  'Ravi K': Obj.faceRider,
  'Dr. Amita Rao': Obj.faceAmita,
  'Dr. Marcus Rivera': Obj.faceMarcus,
  'Dr. Lakshmi Iyer': Obj.faceMeera,
  'Dr. Rina Desai': Obj.faceRina,
  'Dr. Nadia Okafor': Obj.faceKavya,
  'Dr. Meera Nair': Obj.faceMeera,
  'Dr. Neha Sharma': Obj.faceKavya,
  'Sunita Deshmukh': Obj.faceSunita,
  'Arjun Mehta': Obj.faceRohan,
  'Kavya Rao': Obj.faceIra,
  'Dr. Karthik Kulkarni': Obj.faceKarthik,
  'Rohit Joshi': Obj.faceRaj,
};

/// The other doctors of the samples: a bust for a first name, spread over four by the last one.
const _hers = [Obj.faceAmita, Obj.faceKavya, Obj.faceRina, Obj.faceMeera];
const _his = [Obj.faceVikram, Obj.faceKarthik, Obj.faceArjun, Obj.faceMarcus];
const _herNames = ['Kavya', 'Sneha', 'Ananya', 'Meera', 'Priya', 'Divya', 'Leela', 'Anita'];
const _hisNames = ['Arjun', 'Vikram', 'Rohan', 'Farhan', 'Sanjay', 'Karthik', 'Imran', 'Joseph'];
const _lastNames = ['Menon', 'Bhat', 'Kulkarni', 'Shetty', 'Krishnan', 'Gupta', 'Nambiar', 'Reddy', 'Kumar'];

Obj? _face(String name) {
  if (_faces[name] case final face?) return face;
  if (!name.startsWith('Dr. ')) return null;
  final parts = name.substring(4).split(' '), first = parts.first;
  final last = parts.length < 2 ? 0 : math.max(0, _lastNames.indexOf(parts.last));
  for (final (names, faces) in [(_herNames, _hers), (_hisNames, _his)]) {
    final i = names.indexOf(first);
    if (i >= 0) return faces[(i + last) % 4];
  }
  return null;
}

final _places = {
  RegExp('scan', caseSensitive: false): Obj.xray,
  RegExp('pharmac|sample online', caseSensitive: false): Obj.shop,
  RegExp('lab|diagnos', caseSensitive: false): Obj.lab,
  RegExp('hospital|clinic|uphc|dental care', caseSensitive: false): Obj.hospital,
  RegExp('health|insur', caseSensitive: false): Obj.insurance,
  RegExp('food|nutrition|mfc', caseSensitive: false): Obj.calorie,
};

Obj? _place(String name) {
  for (final MapEntry(key: words, value: obj) in _places.entries) {
    if (words.hasMatch(name)) return obj;
  }
  return null;
}
