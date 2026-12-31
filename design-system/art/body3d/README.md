# The 3D body

Makes the files in `app/packages/emd_body3d/assets`:

| Files | What |
|---|---|
| `f_person`, `m_person` | the woman and the man, a net and one picture on it |
| `*_glass` | the same figure without folds, for the body of glass |
| `*_organs`, `*_bones`, `*_muscles`, `*_vessels`, `*_nerves`, `*_lymph` | what lies inside, simple and friendly, about 590 parts per figure, a hundred of them only in the list |
| `stills/*`, `views/*` | the body as a still picture for each view, and the small ones on the keys, both clear round the body |
| `true/*` | each of these parts once more, as measured, in fine detail: 394 files for both figures. Of most pairs only the left one, the app mirrors it. Many large vessels have both, they are not alike (`OWN_RIGHT` in `names.py`) |

The simple form may bend the truth a little so that one likes to look at it. The true form may not: its shape comes from measured models.

**No clinician has looked at it yet.** Never call it medically checked (`app/OPEN.md`).

## Sources

| Part | Source | Licence |
|---|---|---|
| Bones, muscles, vessels, most organs: one measured man | [BodyParts3D](https://dbarchive.biosciencedbc.jp/en/bodyparts3d/) 4.0 (DBCLS) | CC BY 4.0 |
| Womb with its vessels and bands, tubes, ovaries, vagina, milk glands, shape of her hip bones, tonsils, large saliva glands, fat apron of the belly, one lymph node cut open; brain with its inner parts, lungs and liver in detail | [Human Reference Atlas](https://humanatlas.io) (HuBMAP, NIH) | CC BY 4.0 |
| What no free model holds | drawn by us after the textbook, see below | ours |
| The net that carries the inside into the two people | [Anny](https://github.com/naver/anny) (Naver Labs). Never its part "smplx", that one is not for commercial use | Apache-2.0, shapes CC0 |
| The two people as pictures | drawn from our own text (`people/people.json`) by FLUX.2 klein 4B | model Apache-2.0 |
| From picture to net | TripoSG (VAST), weights `VAST-AI/TripoSG` | MIT |

The app has to show the credit line: `bodyCredit` in `emd_body3d`. The two people are made up and look like no real person.

**Drawn by us** on and between the measured parts, the way textbooks such as Gray's Anatomy (1918) describe them. `ours` in `outer.py` and the
makers behind it, and `drawn.py`:

| | |
|---|---|
| Muscles | all of the face and scalp, chewing and temple muscles, broad back muscle, straight belly muscle, the two inner layers of the belly, square muscle of the lower back, short toe lifter |
| Nerves | all but brain and seeing nerves: spinal cord, spine, ribs, arms, legs, head, skin, vagus, the chain beside the spine |
| Vessels | brain veins, vessels of face and neck, those of the ovaries, a picture of the smallest ones |
| Lymph | all nodes, vessels and both ducts. Only the open node is measured |
| Joints | the bands of shoulder, elbow, wrist, hip and ankle, the long band of the spine. The knee is measured |
| Organs | the simple lungs, thyroid, the four small glands on it, ear from the drum inwards, insides of the eye, nose and throat, air rooms of the face, tear ducts, linings of heart, lungs and belly, the fold that holds the bowel, the sheets in the skull, pea glands, her urine outlet, skin, nail, marrow |

They show way, place and size, not every branch. A thin part stands on its page beside measured bones or organs, which are pale there
(`BESIDE` in `rest.py` and `true.py`, colour `resting`), so that one sees where it lies.

## Make it again

Python 3.13 with `bpy`, `embreex`, `libigl`, `scipy`, `scikit-image`, `pillow`, `anny`, `torch`, `roma`, `trimesh`, `pymeshlab`, `xatlas`,
`opencv-python`, `matplotlib`, `diffusers`, `transformers`. No graphics card needed. Start each with `python -I`.

```
THE PEOPLE (people/)                                   THE INSIDE

draw.py people.json work        front, in clothes      fetch.sh models           750 MB, only the first time
   │  cut.py, shape.py          net of body and head      │
fuse.py weights work f          one skin, in metres    pieces.py models work     the measured man, lighter
   │                                                      │
comb.py work m                  no light through hair     │
   │                                                      │
tint.py work f                  rough colours          fit.py work               Anny's net on his skin
   │                                                      │
draw.py work/paint_f.json work  body and head painted  organs.py, drawn.py       soft clay, still inside the man
   │                                                      │
paint.py work f                 one picture on it         │
   │                                                   rest.py models work       small and inner parts, lymph system
   │                                                      │
   ├── glass.py work f          body of glass             │
   └── wear.py work f ──────────────────────────────► layers.py models work     all of it in both people
                                                          │
                                                       toy.py work               the friendly organs
                                                       true.py models work       every part in detail
                                                          │
                                                       ship.py work ../../../app/packages/emd_body3d/assets
```

One part or one layer only: `rest.py models work lymph`, `true.py models work heart`, `layers.py models work f organs`, `ship.py work <assets> f`.

- `people/marks.json` holds what a person has marked by eye on each figure: joints, fingers, neck, where skin and cloth end, spots to calm.
  A new figure needs new marks. `painted` holds pairs of places, on the shape and on the picture of it (eyes, nose, mouth, ears): the painter
  keeps the outline but sets a face up to 4 cm too high, and then nose and mouth look wrong from the side.
- The painter does not paint a head at half a turn (45 degrees): it turns it to the front. Front, sides and back are enough.
- A picture takes 13 GB of memory and 3 to 8 minutes, a net 25 minutes. Never run both at once on 16 GB.
- Two pictures never have quite the same light. `paint.py` lets light and shade run over softly for centimetres and changes the lines at once
  (`cut` in the marks: how far round the head the front picture reaches), so there is no seam and no double brow.
- The painter gets the shape in rough flat colours. With grey clay it leaves the arms grey. Never ask it for muscles or a bare body: what lies
  inside comes from measured models only.
- The archive names a few right parts left and the other way round (short thumb bender, throat, a leg vein). `side` in `names.py` goes by where a
  part lies. Twelve vessels carry the name of a vessel elsewhere, such as a kidney artery called lung artery: `RENAMED` in `pieces.py`. They
  were found by looking for pieces that touch no other piece of their part. One leg vein lies on the wrong side and is left out.
- Red is fresh blood, blue is used blood. So lung arteries are blue and lung veins red, as in every atlas (`blood` in `names.py`).
- One man is carried into both figures (`carry.py`): his skin says where each place of the body goes, and everything between follows.
- Straight bones are carried as a whole and stay straight. Vessels are carried by their middle line and stay round.
- The band of the thigh and the heel tendon are made again as one smooth sheet (`band` in `pieces.py`): as measured, their two sides cross.
- `ship.py` lays each true form on its simple one, so the one can turn into the other in its place. It names the parts that fit badly: look
  at those.
- The fine skin of the true parts is no picture. `tissue.py` gives each point its colour and five numbers (wet, grain, net, lobes, fibres),
  `tissue.fmat` in the app works the rest out for every dot of the screen.
- The still pictures are taken from the app itself, after the nets are done:

```
cd app/packages/emd_body3d && flutter test test/still_places_test.dart --dart-define=WRITE=true     where the parts lie on them
cd app/apps/patient && flutter build web --release --no-web-resources-cdn -t ../../packages/emd_body3d/tool/stills.dart -o /tmp/stills
python3 -m http.server 8932 -d /tmp/stills          and beside it:  node stills.cjs /tmp/shots     5 minutes
python -I stills.py /tmp/shots ../../../app/packages/emd_body3d/assets
```

- One part alone, such as `design-system/body/heart.webp`: open the same page with `&part=Heart`, 342 by 388 points at three times the size, on white and on
  black, wait 25 seconds until the true form is there, then `clear` and `smaller` of `stills.py`.

- Do not name a file here `warp.py`: Anny needs a library of that name.

## What differs from life

- She has his bones and muscles, fitted to her. Only the shape of her hips is her own. In detail, her parts are his too.
- The simple organs are rounder and a little thicker, the simple heart is 12% larger and lies 8 mm further forward.
- The heads of the two people are larger than life, and so are eyes, brain and skull inside them.
- The roots of the teeth are left out where the mouth stands alone. The colours of the true parts are ours, after the textbook.
- Thin nerves are thicker, so that one sees them on a phone.
- Smallest vessels, skin, nail, marrow and the open lymph node are far larger than life. In the body they are a small mark at their place.
- Not in the picture unless asked for (`hidden`): what is small, lies inside another part or would cover others, such as the insides of the
  brain, the joint bands or the heart sac. They stand in the list.
- Left out on purpose: the outer sex organs, what only a pregnancy brings, and muscles, nerves and vessels too small to have a use here.
- `whole_body.dart` in the tests of `emd_body3d` holds the full list. A part that gets lost on the way fails the test.
