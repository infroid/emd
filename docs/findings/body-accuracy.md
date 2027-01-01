# How accurate the body is

As of 1 January 2027 (IST). **No clinician has looked at it yet. Nothing here is medically verified.** This page says where each part comes from,
what was compared with published measurements, what is missing, and what a clinician should look at first.

## Where a part comes from

| | How many | Shape | Risk |
|---|---|---|---|
| Measured in one man ([BodyParts3D](https://dbarchive.biosciencedbc.jp/en/bodyparts3d/)) | most bones, muscles, vessels, organs | as measured | low: one body, and bodies differ |
| Measured in one woman and one man ([Human Reference Atlas](https://humanatlas.io)) | womb, tubes, ovaries, vagina, milk glands, tonsils, large saliva glands, inner parts of the brain | as measured, laid into the man by its neighbours | low to medium: the place is ours |
| Drawn by us | about 130 parts, listed below | after the textbook, on the measured bones and organs beside it | **highest** |
| 731 smaller parts inside 161 big ones | `design-system/art/body3d/details.txt` | 436 are measured pieces under their own names. 99 are single pieces of what we drew. 196 are told apart by a rule or a colour of ours (`rules.py`), such as the three parts of a bone | as the part they belong to. Where the border is ours: medium |

"After the textbook" means: the way, the place and the neighbours that [Gray's Anatomy, 1918](https://archive.org/details/anatomyofhumanbo1918gray)
describes. We did not trace its plates, and nobody has laid each part beside them line by line.

## Parts drawn by us, and what they follow

| Group | Parts | Follows |
|---|---|---|
| Face and trunk muscles | face, scalp, chewing, temple, inner chewing, broad back, straight belly, two inner belly layers, square muscle of the lower back, short toe lifter, sole band | Gray's, Myology |
| Nerves | all but the brain and the seeing nerves | Gray's, Neurology. Shoulder nerve: height checked, see sizes |
| Lymph | nodes, vessels, both ducts. The open node is measured | Gray's, The Lymphatic System |
| Joint bands | shoulder, elbow, wrist, hip, ankle, fingers, toes, jaw, collarbone, pelvis, both long bands of the spine, gliding sacs, socket lips | Gray's, Syndesmology. Ankle: [Golanó 2010](https://doi.org/10.1007/s00167-010-1100-x). Hip: [Martin 2008](https://doi.org/10.1016/j.arthro.2007.08.024) (not read in full), [Telleria 2014](https://doi.org/10.1002/ca.22272) (not read in full) |
| Ear | canal, eardrum, hearing bones, inner ear, tube to the throat | Gray's, Organs of the Senses. Rings: [Della Santina 2005](https://doi.org/10.1007/s10162-005-0003-x), [Bradshaw 2010](https://doi.org/10.1007/s10162-009-0195-6). Snail: [Erixon 2009](https://doi.org/10.1097/MAO.0b013e31818a08e8) (not read in full), [Pietsch 2022](https://doi.org/10.1038/s41598-022-08731-x) (not read in full). Tube: [Ishijima 2000](https://doi.org/10.1177/000348940010900603) (not read in full) |
| Eye, nose, throat | inside of the eye, tear ducts, nose, air rooms, palate, throat, vocal cords | Gray's, Organs of the Senses, Splanchnology. Air rooms: [Sahlstrand-Johnson 2011](https://doi.org/10.1186/1471-2342-11-8), [Wiebracht 2014](https://doi.org/10.1055/s-0034-1376195) |
| Heart wiring | starter, paths, relay, main wire, left and right wires | Gray's, Angiology. [Sánchez-Quintana 2005](https://doi.org/10.1136/hrt.2003.031542). Bundle of His about 18 mm ([StatPearls](https://www.ncbi.nlm.nih.gov/books/NBK531498/)) |
| Outer sex organs | penis, scrotum, vulva, clitoris | Gray's, Splanchnology. How much women differ: [Lloyd 2005](https://doi.org/10.1111/j.1471-0528.2004.00517.x) (not read in full), [Kreklau 2018](https://doi.org/10.1111/1471-0528.15387) (not read in full) |
| Linings and folds | sacs of heart, lungs and belly, sheets in the skull, fold of the small bowel | Gray's, Splanchnology, Neurology |
| Far larger than life | skin, nail, marrow, air sacs, smallest vessels, inside of a tooth | Gray's, Integument, Histology. A picture of the kind, no real place |

## Sizes, ours beside those of others

`design-system/art/body3d/sizes.py` measures them again after every change.

| Size | Ours, mm | Measured by others, mm | | By whom |
|---|---|---|---|---|
| Eye, front to back | 24.4 | 22 to 24.8 | fits | [Bekerman 2014, 250 adults](https://doi.org/10.1155/2014/503645) (not read in full) |
| Eye, height | 26.1 | 21 to 27 | fits | [the same, widest range](https://doi.org/10.1155/2014/503645) (not read in full) |
| Clear window of the eye, across | 13.0 | 11 to 12.5 | **large** | [Rüfer 2005, 242 men](https://doi.org/10.1097/01.ico.0000148312.01805.53) (not read in full) |
| Eardrum, height | 9.6 | 8.3 to 10.8 | fits | [Talas 2021, 20 ears](https://doi.org/10.28920/dhm51.1.10-17) (not read in full) |
| Eardrum, width | 8.1 | 6.9 to 9.1 | fits | [the same](https://doi.org/10.28920/dhm51.1.10-17) (not read in full) |
| Tube from ear to throat | 39.5 | 32.8 to 41.2 | fits | [Ishijima 2000, 11 ears](https://doi.org/10.1177/000348940010900603) (not read in full) |
| Air room of the cheek, height | 30.8 | 30 to 34 | fits | [CT of 60 people, 2011](https://doi.org/10.1186/1471-2342-11-8) |
| Air room of the cheek, width | 25.3 | 23 to 25 | **large** | [the same](https://doi.org/10.1186/1471-2342-11-8) |
| Air room of the cheek, depth | 35.4 | 34 to 36 | fits | [the same](https://doi.org/10.1186/1471-2342-11-8) |
| Air room of the forehead, depth | 11.1 | 9 to 11 | **large** | [the same](https://doi.org/10.1186/1471-2342-11-8) |
| Air room behind the nose, height | 19.7 | 18.5 to 27.5 | fits | [Wiebracht 2014, 90 people](https://doi.org/10.1055/s-0034-1376195) |
| Starter of the heartbeat, length | 13.5 | 11 to 16 | fits | [Sánchez-Quintana 2005, 47 hearts](https://doi.org/10.1136/hrt.2003.031542) |
| Left kidney, length | 107.8 | 100 to 125 | fits | [Emamian 1993, 665 adults, middle 112](https://doi.org/10.2214/ajr.160.1.8416654) (not read in full) |
| Right kidney, length | 105.9 | 97 to 122 | fits | [the same, middle 109](https://doi.org/10.2214/ajr.160.1.8416654) (not read in full) |
| Balance rings, radius: front, back, level | 3.4, 3.3, 2.7 | 3.43 ± 0.23, 3.32 ± 0.19, 2.69 ± 0.20 | fits | [Bradshaw 2010, 34 ears](https://doi.org/10.1007/s10162-009-0195-6) |
| Shoulder nerve below the top of the shoulder | about 50 | 61 in front, 49 behind | fits | [Cetik 2006, 24 shoulders](https://doi.org/10.2106/JBJS.E.01375) (not read in full) |
| Main wire of the heart, with its round ends | 20 | about 18 | fits | [StatPearls](https://www.ncbi.nlm.nih.gov/books/NBK531498/) |

What does not fit, and why it stays:

- **His eye is large** (26 mm high, the middle of 250 people is 24), and its clear window with it. That is how this man was measured.
- **Air rooms of cheek and brow** are less than half a millimetre over the range of the averages. Real ones differ far more: 15.7 ± 5.3 cm³ for one
  cheek ([Sahlstrand-Johnson 2011](https://doi.org/10.1186/1471-2342-11-8)).

Compared with no measurement yet: hearing bones, vocal cords, relay of the heartbeat, saliva glands, lymph nodes, the nerves apart from the
shoulder nerve, the gliding sacs, the ducts of the tear glands, the outer sex organs (the two papers give ranges that we have not seen).

## Known differences from life

- The nerve of the eye leaves at the middle of its back. In life it leaves a few millimetres nearer to the nose: in
  [Jonas 2015](https://doi.org/10.1371/journal.pone.0138701) (not read in full) its middle lies 4.8 mm from the point of sharpest sight.
- Her womb (67 mm) and ovary (26 mm) are those of one measured woman. By the textbook both are small for a young adult.
- His testicles are measured, and by the textbook small (36 mm high).
- Gliding sacs are fuller than healthy ones, which are almost flat. Thin nerves and small vessels are thicker than life:
  the vessels on the heart lie where they were measured, 0.8 mm wider all in all.
- Where the heart's vessels run below the fat of its grooves (the round-going artery, the collecting vein), only what shows through is drawn.
- Some parts differ much from person to person: nerve networks, lymph nodes, outer sex organs, wires of the heart, air rooms. We show one form of
  each, and the page does not say so yet.

## What is missing

| Missing | Why |
|---|---|
| What only a pregnancy brings | waits for a clinician and a lawyer, Aman's decision of 1 January 2027 |
| Wisdom teeth | the measured man has 28 teeth |
| Throat tonsil (adenoid) and tongue tonsil | no model. In most adults the first has shrunk |
| Thin sheets round brain and cord, sheaths of the hand tendons | as thin as paper, they would hide what they wrap |
| Smallest muscles, nerves and vessels | too small to have a use here |

`app/packages/emd_body3d/test/whole_body.dart` holds the list of what has to be there.

## For a clinician, riskiest first

Each line can be answered with right, wrong or "say it differently". Search for the name in the body map.

| | Look at | Question |
|---|---|---|
| 1 | Wiring of the heartbeat, and the heart that beats with the last measured pulse | Right ways and places? Can a heart that beats on the screen calm or frighten somebody wrongly? |
| 2 | Shoulder nerve, leg nerve network, sciatic nerve, pelvic floor nerve, arm nerves | Would somebody with pain or numbness draw a wrong conclusion from the way shown? |
| 3 | Vulva, clitoris, penis, scrotum | Right, and worded so that nobody thinks their own body is wrong? |
| 4 | Womb, ovary, egg tube with their vessels | Right place beside bladder and bowel, and is the size a problem? |
| 5 | Lymph nodes and ducts | Right groups in the right places? Could somebody take a drawn node for a lump? |
| 6 | Inside of the eye, inner ear, eardrum, ear tube | Right shape, and is the place of the eye nerve good enough? |
| 7 | Joint bands of shoulder, hip and ankle, gliding sacs, socket lips, back bands of the spine | Right start and end of each band? |
| 8 | Air rooms of the face, vocal cords, throat, soft palate | Right place and size? |
| 9 | Face muscles, deep belly muscles | Right layers and ways? |
| 10 | The plain names, above all "sac", "wire", "air room", "gliding sac", "socket lip" | Would a patient understand the same as you? |

## How this was checked

According to PubMed, where all papers above but StatPearls are listed, each DOI belongs to the paper named. What could not be settled from an
abstract is marked "(not read in full)".

Coverage: the papers without that mark were read through an automatic summary of their full text, not the text itself, so check an exact number
against the paper before it is used again. No search for newer or contradicting studies was made for each part.

Free in PubMed Central: [Bekerman 2014](https://pmc.ncbi.nlm.nih.gov/articles/PMC4238270/), [Bradshaw 2010](https://pmc.ncbi.nlm.nih.gov/articles/PMC2862918/),
[Della Santina 2005](https://pmc.ncbi.nlm.nih.gov/articles/PMC2504595/), [Golanó 2010](https://pmc.ncbi.nlm.nih.gov/articles/PMC2855022/),
[Pietsch 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC8943032/), [Sahlstrand-Johnson 2011](https://pmc.ncbi.nlm.nih.gov/articles/PMC3080316/),
[Sánchez-Quintana 2005](https://pmc.ncbi.nlm.nih.gov/articles/PMC1768731/), [Talas 2021](https://pmc.ncbi.nlm.nih.gov/articles/PMC8313787/),
[Wiebracht 2014](https://pmc.ncbi.nlm.nih.gov/articles/PMC4240762/).
