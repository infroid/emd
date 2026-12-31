/// The full list: what a textbook of anatomy names, in the plain words of the app. A part that gets lost on the way into the app fails the test.
/// Left out on purpose: the outer sex organs, what only a pregnancy brings, and muscles, nerves and vessels too small to have a use here.
library;

const shownOrgans = {
  'Brain',
  'Eyes',
  'Ears',
  'Tear glands',
  'Mouth and tongue',
  'Saliva glands',
  'Tonsils',
  'Voice box',
  'Windpipe',
  'Lungs', //
  'Heart',
  'Thyroid',
  'Food pipe',
  'Stomach',
  'Liver',
  'Gallbladder',
  'Pancreas',
  'Spleen',
  'Small bowel',
  'Large bowel', //
  'Kidneys', 'Adrenal glands', 'Urine pipes', 'Bladder',
};

const ofWomen = {
  'Womb and ovaries', 'Womb', 'Egg tube', 'Ovary', 'Birth canal', 'Ligaments of the womb', 'Milk glands', //
  'Womb artery', 'Womb vein', 'Ovary artery', 'Ovary vein',
};

const ofMen = {
  'Prostate and seed glands', 'Prostate', 'Seed glands', 'Seed ducts', 'Seed store', 'Testicles', 'Pea glands', //
};

const wholeBody = {
  ...shownOrgans,

  // brain
  'Front lobe of the brain', 'Top lobe of the brain', 'Side lobe of the brain', 'Back lobe of the brain', //
  'Island of the brain', 'Belt fold of the brain', 'Little brain', 'Brain stem', 'Bridge between the brain halves', //
  'Chambers of the brain', 'Relay centre of the brain', 'Control centre of the brain', 'Memory centre of the brain', //
  'Alarm centre of the brain', 'Movement centres of the brain', 'Tough sheets between the brain parts',

  // senses, nose and throat
  'Inside of the eye', 'Tear ducts', 'Hearing bones and eardrum', 'Inner ear', 'Inside of the nose', //
  'Air rooms of the face', 'Tongue', 'Soft palate', 'Throat',

  // glands
  'Pituitary gland', 'Sleep gland', 'Four small neck glands', 'Thymus',

  // heart, chest and belly
  'Heart valves',
  'Heart sac',
  'Lining of the lungs',
  'Lining of the belly',
  'First part of the small bowel',
  'Appendix', //
  'Back passage', 'Bile ducts', 'Fat apron of the belly', 'Fold that holds the small bowel', 'Urine outlet',

  // skin and marrow
  'Skin', 'Nail', 'Bone marrow',

  // lymph
  'Neck lymph nodes', 'Armpit lymph nodes', 'Elbow lymph nodes', 'Chest lymph nodes', 'Belly lymph nodes', //
  'Pelvis lymph nodes', 'Groin lymph nodes', 'Lymph nodes behind the knee', 'Lymph vessels of the arm', //
  'Lymph vessels of the leg', 'Main lymph duct', 'Right lymph duct', 'Inside of a lymph node',

  // nerves
  'Spinal cord', 'Nerves of the spine', 'Nerve ends of the spine', 'Nerves between the ribs', 'Vagus nerve', //
  'Breathing nerve', 'Arm nerve network', 'Middle arm nerve', 'Funny bone nerve', 'Back of arm nerve', //
  'Front upper arm nerve', 'Shoulder nerve', 'Shoulder blade nerves', 'Inner arm skin nerves', 'Sciatic nerve', //
  'Shin nerve', 'Calf nerve', 'Front thigh nerve', 'Inner thigh nerve', 'Buttock nerves', 'Pelvic floor nerve', //
  'Outer thigh skin nerve', 'Back thigh skin nerve', 'Calf skin nerve', 'Groin nerves', 'Automatic nerve chain', //
  'Belly nerve network', 'Smelling nerves', 'Seeing nerves', 'Eye moving nerves', 'Face feeling nerve', //
  'Face moving nerve', 'Hearing and balance nerve', 'Throat and taste nerve', 'Shoulder lifting nerve', //
  'Tongue nerve', 'Back of the head nerve', 'Neck skin nerves', 'Voice nerves',

  // vessels
  'Main artery',
  'Upper main vein',
  'Lower main vein',
  'Heart arteries',
  'Heart veins',
  'Lung artery',
  'Lung arteries', //
  'Lung veins', 'Neck artery', 'Neck vein', 'Outer neck vein', 'Brain arteries', 'Brain veins', 'Eye artery', //
  'Face and scalp artery', 'Face artery and vein', 'Collarbone artery', 'Collarbone vein', 'Upper arm artery', //
  'Upper arm vein', 'Forearm arteries', 'Forearm veins', 'Hand arteries', 'Hand veins', 'Skin veins of the arm', //
  'Liver arteries', 'Liver veins', 'Bowel arteries', 'Bowel veins', 'Stomach arteries', 'Stomach veins', //
  'Spleen artery', 'Spleen vein', 'Kidney arteries', 'Kidney veins', 'Hip arteries', 'Hip veins', 'Pelvic veins', //
  'Thigh artery', 'Thigh vein', 'Knee artery', 'Knee vein', 'Lower leg arteries', 'Lower leg veins', 'Foot arteries', //
  'Foot veins', 'Long skin vein of the leg', 'Smallest blood vessels',

  // muscles
  'Face muscles', 'Scalp muscle', 'Eye ring muscles', 'Mouth ring muscle', 'Frown muscles', 'Nose muscles', //
  'Upper lip muscles', 'Smile muscles', 'Cheek muscles', 'Chin and lower lip muscles', 'Ear muscles', 'Eye muscles', //
  'Chewing muscle', 'Temple muscle', 'Inner chewing muscles', 'Swallowing muscles', 'Throat muscles', //
  'Front neck muscle', 'Side neck muscles', 'Skin muscle of the neck', 'Neck and shoulder muscle', 'Shoulder muscle', //
  'Rotator cuff', 'Shoulder blade muscles', 'Chest muscle', 'Small chest muscle', 'Side chest muscle', 'Rib muscles', //
  'Breathing muscle',
  'Straight belly muscle',
  'Side belly muscle',
  'Inner side belly muscle',
  'Deepest belly muscle', //
  'Middle line of the belly', 'Square muscle of the lower back', 'Broad back muscle', 'Deep back muscles', //
  'Pelvic floor', 'Biceps', 'Triceps', 'Under the biceps', 'Front of the forearm', 'Back of the forearm', //
  'Forearm turners', 'Hand muscles', 'Hip flexor', 'Buttock muscle', 'Side hip muscles', 'Deep hip muscles', //
  'Front thigh muscle', 'Back thigh muscles', 'Inner thigh muscles', "Tailor's muscle", 'Outer thigh band', //
  'Calf muscle', 'Lower calf muscle', 'Deep calf muscles', 'Shin muscles', 'Outer calf muscles', 'Foot muscles', //
  'Short toe lifter',

  // bones and joints
  'Skull', 'Jaw', 'Front teeth', 'Corner teeth', 'Small chewing teeth', 'Chewing teeth', 'Nose cartilage', //
  'Tongue bone', 'Voice box cartilage', 'Top neck bone', 'Second neck bone', 'Spine disks', //
  'Tailbone and base of the spine', 'Breastbone', 'Rib cartilage', 'Collarbone', 'Shoulder blade', 'Upper arm bone', //
  'Forearm bone, thumb side', 'Forearm bone, little finger side', 'Wrist bones', 'Hip bone', 'Thigh bone', 'Kneecap', //
  'Shin bone', 'Outer shin bone', 'Ankle bone', 'Heel bone', 'Foot arch bones', 'Bead bones of the foot', //
  'Neck vertebra 3', 'Neck vertebra 4', 'Neck vertebra 5', 'Neck vertebra 6', 'Neck vertebra 7', //
  'Chest vertebra 1', 'Chest vertebra 12', 'Lower back vertebra 1', 'Lower back vertebra 5', 'Rib 1', 'Rib 12', //
  'Thumb, tip bone', 'Little finger, tip bone', 'Big toe, tip bone', 'Little toe, tip bone', //
  'Long band of the spine', 'Shoulder joint bands', 'Elbow joint bands', 'Wrist joint bands', 'Hip joint bands', //
  'Knee ligaments', 'Knee cushions', 'Ankle joint bands',
};
