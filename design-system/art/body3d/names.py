"""Plain names for the pieces. Pieces with the same plain name on the same side are one part in the app: both heads of the biceps, the
branches of an artery. The medical name of the part stands beside it."""

import re

NUMBER = "first second third fourth fifth sixth seventh eighth ninth tenth eleventh twelfth".split()
FINGER = {"thumb": "Thumb", "index finger": "Index finger", "middle finger": "Middle finger", "ring finger": "Ring finger", "little finger": "Little finger", "big toe": "Big toe", "second toe": "Second toe", "third toe": "Third toe", "fourth toe": "Fourth toe", "little toe": "Little toe"}
END = {"distal": "tip bone", "middle": "middle bone", "proximal": "first bone"}
RAY = {"first": ("Thumb", "Big toe"), "second": ("Index finger", "Second toe"), "third": ("Middle finger", "Third toe"), "fourth": ("Ring finger", "Fourth toe"), "fifth": ("Little finger", "Little toe")}

BONES = [
    (r"^(frontal|parietal|occipital|temporal|sphenoid|ethmoid|maxilla|zygomatic|nasal bone|lacrimal bone|palatine|vomer|inferior nasal concha)", "Skull", "Cranium"),
    (r"nasal cartilage|alar cartilage", "Nose cartilage", "Nasal cartilage"),
    (r"^mandible", "Jaw", "Mandible"),
    (r"^atlas", "Top neck bone", "Atlas, C1"),
    (r"^axis", "Second neck bone", "Axis, C2"),
    (r"^intervertebral disk", "Spine disks", "Intervertebral disks"),
    (r"^sacrum", "Tailbone and base of the spine", "Sacrum and coccyx"),
    (r"^coccyx", "Tailbone", "Coccyx"),
    (r"^hip bone", "Hip bone", "Ilium, ischium, pubis"),
    (r"^femur", "Thigh bone", "Femur"),
    (r"^patella", "Kneecap", "Patella"),
    (r"^tibia", "Shin bone", "Tibia"),
    (r"^fibula", "Outer shin bone", "Fibula"),
    (r"^calcaneus", "Heel bone", "Calcaneus"),
    (r"^talus", "Ankle bone", "Talus"),
    (r"^(cuboid|.*cuneiform bone|navicular bone of)", "Foot arch bones", "Tarsal bones"),
    (r"^sesamoid", "Bead bones of the foot", "Sesamoid bones"),
    (r"^clavicle", "Collarbone", "Clavicle"),
    (r"^scapula", "Shoulder blade", "Scapula"),
    (r"^humerus", "Upper arm bone", "Humerus"),
    (r"^radius", "Forearm bone, thumb side", "Radius"),
    (r"^ulna", "Forearm bone, little finger side", "Ulna"),
    (r"^(capitate|hamate|lunate|pisiform|scaphoid|trapezium|trapezoid|triquetral)", "Wrist bones", "Carpal bones"),
    (r"^hyoid", "Tongue bone", "Hyoid bone"),
    (r"^(thyroid|cricoid|arytenoid|corniculate|cuneiform) cartilage", "Voice box cartilage", "Laryngeal cartilages"),
    (r"manubrium|xiphoid|sternum", "Breastbone", "Sternum"),
    (r"costal cartilage", "Rib cartilage", "Costal cartilage"),
]

TEETH = [(r"incisor", "Front teeth", "Incisors"), (r"canine", "Corner teeth", "Canines"), (r"premolar", "Small chewing teeth", "Premolars"), (r"molar", "Chewing teeth", "Molars")]

MUSCLES = [
    (r"^diaphragm", "Breathing muscle", "Diaphragm"),
    (r"biceps brachii", "Biceps", "Biceps brachii"),
    (r"triceps brachii|anconeus", "Triceps", "Triceps brachii"),
    (r"^brachialis|coracobrachialis", "Under the biceps", "Brachialis, coracobrachialis"),
    (r"deltoid", "Shoulder muscle", "Deltoid"),
    (r"pectoralis major", "Chest muscle", "Pectoralis major"),
    (r"pectoralis minor|subclavius", "Small chest muscle", "Pectoralis minor, subclavius"),
    (r"trapezius", "Neck and shoulder muscle", "Trapezius"),
    (r"rhomboid|levator scapulae", "Shoulder blade muscles", "Rhomboids, levator scapulae"),
    (r"supraspinatus|infraspinatus|teres minor|subscapularis", "Rotator cuff", "Rotator cuff"),
    (r"teres major", "Lower shoulder muscle", "Teres major"),
    (r"serratus anterior", "Side chest muscle", "Serratus anterior"),
    (r"serratus posterior|levatores costarum|transversus thoracis|intercostal", "Rib muscles", "Intercostals"),
    (r"external oblique", "Side belly muscle", "External oblique"),
    (r"linea alba", "Middle line of the belly", "Linea alba"),
    (r"iliocostalis|longissimus|spinalis|semispinalis|rotator|interspinal|intertransvers|multifid|splenius|obliquus capitis|rectus capitis", "Deep back muscles", "Erector spinae and neighbours"),
    (r"psoas|iliacus", "Hip flexor", "Iliopsoas"),
    (r"gluteus maximus", "Buttock muscle", "Gluteus maximus"),
    (r"gluteus (medius|minimus)", "Side hip muscles", "Gluteus medius and minimus"),
    (r"piriformis|gemellus|obturator|quadratus femoris", "Deep hip muscles", "Hip rotators"),
    (r"tensor fasciae|iliotibial", "Outer thigh band", "Iliotibial tract"),
    (r"rectus femoris|vastus", "Front thigh muscle", "Quadriceps"),
    (r"sartorius", "Tailor's muscle", "Sartorius"),
    (r"^adductor (brevis|longus|magnus|minimus)|gracilis|pectineus", "Inner thigh muscles", "Adductors"),
    (r"biceps femoris|semimembranosus|semitendinosus", "Back thigh muscles", "Hamstrings"),
    (r"gastrocnemius|plantaris|calcaneal tendon", "Calf muscle", "Gastrocnemius, Achilles tendon"),
    (r"soleus", "Lower calf muscle", "Soleus"),
    (r"popliteus", "Knee pit muscle", "Popliteus"),
    (r"tibialis anterior|extensor hallucis longus|extensor digitorum longus|fibularis tertius", "Shin muscles", "Tibialis anterior and toe extensors"),
    (r"fibularis", "Outer calf muscles", "Fibularis"),
    (r"tibialis posterior|flexor hallucis longus|flexor digitorum longus", "Deep calf muscles", "Tibialis posterior and toe flexors"),
    (r"foot|hallucis|plantar|flexor accessorius|flexor digitorum brevis", "Foot muscles", "Intrinsic muscles of the foot"),
    (r"interosseous membrane of leg", "Sheet between the shin bones", "Interosseous membrane"),
    (r"interosseous membrane of forearm", "Sheet between the forearm bones", "Interosseous membrane"),
    (r"brachioradialis", "Upper forearm muscle", "Brachioradialis"),
    (r"extensor (carpi|digitorum|digiti|indicis|pollicis)|abductor pollicis longus", "Back of the forearm", "Wrist and finger extensors"),
    (r"flexor (carpi|digitorum|pollicis longus)|palmaris longus", "Front of the forearm", "Wrist and finger flexors"),
    (r"pronator|supinator", "Forearm turners", "Pronators, supinator"),
    (r"hand|pollicis|opponens|retinaculum of wrist", "Hand muscles", "Intrinsic muscles of the hand"),
    (r"sternocleidomastoid", "Front neck muscle", "Sternocleidomastoid"),
    (r"scalenus|longus colli|longus capitis", "Side neck muscles", "Scalenes, longus colli"),
    (r"platysma", "Skin muscle of the neck", "Platysma"),
    (r"digastric|mylohyoid|geniohyoid|stylohyoid|sternohyoid|sternothyroid|thyrohyoid|omohyoid|intermediate tendon", "Swallowing muscles", "Hyoid muscles"),
    (r"pharyn|palat|uvul|aryepiglott|crico|aryten|vocalis|genioglossus|hyoglossus|styloglossus", "Throat muscles", "Pharynx and larynx muscles"),
    (r"coccygeus|levator ani|puborectalis|anal sphincter", "Pelvic floor", "Levator ani"),
    (r"(lateral|medial|superior|inferior) (rectus|oblique)$|levator palpebrae", "Eye muscles", "Extraocular muscles"),
]

VESSELS = [
    (r"epigastric", "Trunk {}s", "Intercostal and lumbar {}s"),
    (r"testicular", "Testicle {}", "Testicular {}"),
    (r"azygos", "Back veins", "Azygos and hemiazygos veins"),
    (r"median sacral", "Tailbone {}", "Median sacral {}"),
    (r"brachiocephalic", "Arm and head {}", "Brachiocephalic {}"),
    (r"aorta|(o)?esophageal artery|bronchial artery|c[o]?eliac", "Main artery", "Aorta"),
    (r"superior vena cava", "Upper main vein", "Superior vena cava"),
    (r"inferior vena cava", "Lower main vein", "Inferior vena cava"),
    (r"pulmonary (artery|trunk)", "Lung artery", "Pulmonary artery"),
    (r"pulmonary vein", "Lung veins", "Pulmonary veins"),
    (r"marginal vein|coronary|ventric|cardiac|conus|septal branch|atrial|sinuatrial|sino-atrial|atrioventricular|interventricular", "Heart {}s", "Coronary {}s"),
    (r"hepatic|portal|caudate lobe|cystic", "Liver {}s", "Hepatic {}s"),
    (r"suprarenal", "Adrenal {}s", "Suprarenal {}s"),
    (r"renal|ureteric", "Kidney {}s", "Renal {}s"),
    (r"splenic", "Spleen {}", "Splenic {}"),
    (r"pancrea", "Pancreas {}s", "Pancreatic {}s"),
    (r"pudendal|uterine|vesical", "Pelvic {}s", "Internal pudendal {}s"),
    (r"gastric|gastroduoden|gastro-?epiploic", "Stomach {}s", "Gastric {}s"),
    (r"colic|ileal|jejunal|c[a]?ecal|appendic|ileocolic|mesenteric|sigmoid|rectal|colon", "Bowel {}s", "Mesenteric {}s"),
    (r"carotid", "Neck artery", "Carotid artery"),
    (r"jugular", "Neck vein", "Internal jugular vein"),
    (r"ophthalmic", "Eye artery", "Ophthalmic artery"),
    (r"cerebr|cerebell|callos|splenial|pontine|choroid|communicating|frontobasal|parietal|temporal|occipital|sulcus|basilar|thalam|prefrontal|paracentral|precune|angular|vermian|vertebral|spinal|central branch|labyrinthine", "Brain arteries", "Cerebral arteries"),
    (r"intercostal|subcostal|internal thoracic|musculophrenic|phrenic|lumbar|epigastric|lateral thoracic|costocervical", "Trunk {}s", "Intercostal and lumbar {}s"),
    (r"segmental|lobar|lingular|bronchial|basal|subsuperior|pulmon", "Lung {}s", "Pulmonary {} branches"),
    (r"great saphenous|small saphenous", "Long skin vein of the leg", "Saphenous veins"),
    (r"foot|plantar|metatarsal|tarsal|pedis|arcuate|dorsal digital", "Foot {}s", "Pedal {}s"),
    (r"palmar|digital|metacarpal|pollicis|indicis|carpal|of hand", "Hand {}s", "Palmar and digital {}s"),
    (r"radial artery", "Pulse artery at the wrist", "Radial artery"),
    (r"radial|ulnar|interosseous|antebrachial|median cubital", "Forearm {}s", "Radial and ulnar {}s"),
    (r"subclavian|thyrocervical", "Collarbone {}", "Subclavian {}"),
    (r"cephalic|basilic", "Skin veins of the arm", "Cephalic and basilic veins"),
    (r"brachial|collateral", "Upper arm {}", "Brachial {}"),
    (r"axillary|circumflex humeral|scapular|thoraco|acromial|deltoid|pectoral|cervical|thyroid", "Shoulder {}s", "Axillary and scapular {}s"),
    (r"femoral|perforating", "Thigh {}", "Femoral {}"),
    (r"popliteal|genicular", "Knee {}", "Popliteal {}"),
    (r"tibial|fibular", "Lower leg {}s", "Tibial and fibular {}s"),
    (r"iliac|gluteal|obturator|sacral|iliolumbar", "Hip {}s", "Iliac {}s"),
]

# Where the veins of a place have another name than its arteries.
OWN_NAME = {"Heart veins": "Cardiac veins", "Liver veins": "Hepatic and portal veins", "Forearm arteries": "Ulnar and interosseous arteries"}

ORGANS = {
    "brain": ("Brain", "Cerebrum, cerebellum, brain stem"), "eyes": ("Eyes", "Eyeballs and optic nerves"), "tears": ("Tear glands", "Lacrimal glands"), "ears": ("Ears", "Outer, middle and inner ear"), "mouth": ("Mouth and tongue", "Tongue, palate, gums"),
    "salivary": ("Saliva glands", "Salivary glands"), "tonsils": ("Tonsils", "Tonsils"), "larynx": ("Voice box", "Larynx"), "thyroid": ("Thyroid", "Thyroid"),
    "thymus": ("Thymus", "Thymus"), "windpipe": ("Windpipe", "Trachea and bronchi"), "gullet": ("Food pipe", "Oesophagus"), "heart": ("Heart", "Heart"), "lungs": ("Lungs", "Lungs"),
    "liver": ("Liver", "Liver"), "gallbladder": ("Gallbladder", "Gallbladder"), "stomach": ("Stomach", "Stomach"),
    "spleen": ("Spleen", "Spleen"), "pancreas": ("Pancreas", "Pancreas"), "small_bowel": ("Small bowel", "Small intestine"), "large_bowel": ("Large bowel", "Colon and rectum"),
    "kidneys": ("Kidneys", "Kidneys"), "adrenals": ("Adrenal glands", "Suprarenal glands"), "ureters": ("Urine pipes", "Ureters"), "bladder": ("Bladder", "Urinary bladder"),
    "urethra_m": ("Urine outlet", "Urethra"), "male": ("Prostate and seed glands", "Prostate, seminal vesicles, vas deferens"), "female": ("Womb and ovaries", "Uterus, tubes, ovaries, vagina"),
    "testes": ("Testicles", "Testes"), "breasts": ("Milk glands", "Mammary glands"),
}  # fmt: skip


def bare(name: str) -> str:
    return re.sub(r"\s+", " ", re.sub(r"\b(left|right)\b", "", name.lower())).strip()


OF_ORGAN = r"coronary|conus|marginal|ventricular|pulmonary|lobe|bronch"  # right and left of the organ, not of the body
WHOLE = {"Skull", "Main artery", "Nose cartilage", "Voice box cartilage", "Brain arteries", "Heart veins", "Back veins", "Spleen artery", "Spleen vein"}  # in one piece, like the vessels of the belly
WHOLE |= {f"{organ} {kind}" for organ in ("Bowel", "Liver", "Pancreas", "Stomach") for kind in ("arteries", "veins")}
HALVES = {"Deep back muscles", "Pelvic floor", "Throat muscles", "Trunk arteries", "Trunk veins"}  # these reach the middle, and every piece belongs to one half


# Here the left one is not the right one mirrored: the heart, the liver and the main artery stand in the way, or the lung has a lobe more.
OWN_RIGHT = {"Lung artery", "Lung arteries", "Lung veins", "Heart arteries", "Trunk arteries", "Trunk veins", "Kidney arteries", "Kidney veins", "Adrenal veins"}
OWN_RIGHT |= {"Arm and head vein", "Collarbone artery", "Testicle artery", "Testicle vein"}


def blood(plain: str, kind: str) -> str:
    """Whose colour a vessel has. Red is fresh blood and blue is used blood, so at the lungs it is the other way round, as in every atlas."""
    return {"artery": "vein", "vein": "artery"}[kind] if plain in {"Lung artery", "Lung arteries", "Lung veins"} else kind


def side(plain: str, name: str, x: float) -> str:
    """Left or right: of the part `plain` the piece `name`, `x` metres from the middle. Many small vessels do not say it in their name, and the
    archive mixed up a few pairs (short thumb bender, throat, a leg vein): such a piece belongs to the side it lies on."""
    if plain in WHOLE:
        return ""
    n, lies = name.lower(), "Left" if x > 0 else "Right"
    said = "Left" if re.search(r"\bleft\b", n) else "Right" if re.search(r"\bright\b", n) else ""
    if said and (re.search(OF_ORGAN, n) or said == lies or abs(x) < 0.008):
        return said
    return lies if said or plain in HALVES or abs(x) > 0.02 else ""


def named(name: str, kind: str) -> tuple[str, str]:
    n = bare(name)
    if kind == "bone":
        if m := re.match(rf"({'|'.join(NUMBER)}) (rib|cervical vertebra|thoracic vertebra|lumbar vertebra|metacarpal bone|metatarsal bone)", n):
            k, what = NUMBER.index(m[1]) + 1, m[2]
            if what == "rib":
                return f"Rib {k}", f"Rib {k}"
            if "vertebra" in what:
                part, letter = {"c": ("Neck", "C"), "t": ("Chest", "T"), "l": ("Lower back", "L")}[what[0]]
                return f"{part} vertebra {k}", f"{letter}{k}"
            return f"{RAY[m[1]]['tarsal' in what]}, {'foot' if 'tarsal' in what else 'palm'} bone", f"{'Metatarsal' if 'tarsal' in what else 'Metacarpal'} {k}"
        if m := re.match(r"(distal|middle|proximal) phalanx of (.*)", n):
            return f"{FINGER[m[2]]}, {END[m[1]]}", f"{m[1].capitalize()} phalanx"
    word = kind if kind in ("artery", "vein") else ""
    for pattern, plain, medical in {"bone": BONES, "tooth": TEETH, "muscle": MUSCLES}.get(kind, VESSELS):
        if re.search(pattern, n):
            plain, medical = (x.format(word).replace("arterys", "arteries") for x in (plain, medical))
            return plain, OWN_NAME.get(plain, medical)
    return n.capitalize(), n.capitalize()
