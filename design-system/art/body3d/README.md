# The 3D body

Makes the files in `app/packages/emd_body3d/assets`:

| Files | What |
|---|---|
| `f_person`, `m_person` | the woman and the man, a net and one picture on it |
| `*_glass` | the same figure without folds, for the body of glass |
| `*_organs`, `*_bones`, `*_muscles`, `*_vessels`, `*_nerves`, `*_lymph` | what lies inside, simple and friendly, about 610 parts per figure, more than a hundred of them only in the list |
| `stills/*`, `views/*` | the body as a still picture for each view, and the small ones on the keys, both clear round the body |
| `true/*` | each of these parts once more, as measured, in fine detail: 420 files for both figures, 13 MB packed. Of most pairs only the left one, the app mirrors it. Many large vessels have both, they are not alike (`OWN_RIGHT` in `names.py`) |

The details a person can touch on a part's own page (731 in 161 parts) have no file of their own: they are ranges of triangles in `true/*`.

The simple form may bend the truth a little so that one likes to look at it. The true form may not: its shape comes from measured models.

**No clinician has looked at it yet.** Never call it medically checked (`app/OPEN.md`). Where each group comes from, our sizes beside published
ones, what is still missing and what a clinician should look at first: [docs/findings/body-accuracy.md](../../../docs/findings/body-accuracy.md).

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

**Drawn by us** on and between the measured parts, the way textbooks such as Gray's Anatomy (1918) describe them. `ours` in the makers that
`rest.py` calls, and `drawn.py`:

| | |
|---|---|
| Muscles | all of the face and scalp, chewing and temple muscles, broad back muscle, straight belly muscle, the two inner layers of the belly, square muscle of the lower back, inner chewing muscles, short toe lifter, band of the sole |
| Nerves | all but brain and seeing nerves: spinal cord, spine, ribs, arms, legs, head, skin, vagus, the chain beside the spine, the networks of belly and leg |
| Vessels | brain veins, vessels of face and neck, those of the ovaries, a picture of the smallest ones |
| Lymph | all nodes, vessels and both ducts. Only the open node is measured |
| Joints | the bands of shoulder, elbow, wrist, fingers, hip, pelvis, ankle, toes, jaw and collarbone, the long bands in front of and behind the spine, the lips of the sockets of shoulder and hip, the gliding sacs of shoulder, elbow, hip, knee and heel. The knee is measured |
| Organs | the simple lungs, thyroid, the four small glands on it, ear from the drum inwards, the tube from ear to throat, insides of the eye, the wiring of the heart, vocal cords, a lung sac and a tooth cut open, nose and throat, air rooms of the face, tear ducts, linings of heart, lungs and belly, the fold that holds the bowel, the sheets in the skull, pea glands, urine outlet, skin, nail, marrow. Her outer sex organs and his scrotum (`quiet.py`); the rest of his is measured |

They show way, place and size, not every branch. A thin part stands on its page beside measured bones or organs, which are pale there
(`BESIDE` in `rest.py` and `true.py`, colour `resting`), so that one sees where it lies.

## Make it again

Python 3.13 with `bpy`, `embreex`, `libigl`, `scipy`, `scikit-image`, `pillow`, `anny`, `torch`, `roma`, `trimesh`, `pymeshlab`, `xatlas`,
`opencv-python`, `matplotlib`, `diffusers`, `transformers`. No graphics card needed. Start each with `python -I`, and with
`OPENBLAS_NUM_THREADS=1` before it: beside `bpy`, numpy's own threads crash.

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
                                                       details.py models work    which triangle belongs to which detail (details.txt)
                                                          │
                                                       ship.py work ../../../app/packages/emd_body3d/assets
```

One part or one layer only: `rest.py models work lymph`, `true.py models work heart`, `details.py models work "Heart"`,
`layers.py models work f organs`, `ship.py work <assets> f`. Never two `rest.py` or two organ layers at once: they write the same file, or the
memory runs out.

- `details.txt` lists every detail with its plain and its medical name, and where to find it. 436 are measured pieces. `rule band 0 3-5`
  (99) means single pieces of a part that we drew, in the order in which its maker lays them down. Where the archives hold only the whole, another
  `rule` or `colour` says so (196): the line is then ours, after the textbook, in `rules.py`, each with its reason beside it.
- A triangle goes to the measured piece that lies nearest and looks the same way: where two muscles touch, they look at each other. `border.py`
  then gives crumbs to what lies round them, and `ship.py` cuts the triangles where two details share one skin, so that their line is smooth.
  Look at it again when a part gets new details: light them one by one in the app.
- On its own page the heart has its measured arteries and veins as loose pieces (`heart_vessels` in `organs.py`), made by `organs.py models work
  heart fine`. In the body they are paint.
- `sizes.py work` lays our sizes beside published ones. Run it after a change to a part we drew, and bring the table into `body-accuracy.md`.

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

- The pictures in `design-system/body/`: open the same page with `?figure=m&view=organs` and `&part=Heart`, `&part=Heart&detail=Left main chamber` or
  `&near=1`, 390 by 388 points at three times the size, on white and on black, wait 45 seconds until the true form is there, then `clear` and
  `smaller` of `stills.py` to two thirds. Take them again when the heart or the organs change.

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
- The outer sex organs (`quiet.py`) never stand on the figure and never in the pill row. Searching finds them, and they open alone on a page,
  in plain clay. Decided by Aman on 1 January 2027.
- Left out: what only a pregnancy brings (waits for a clinician and a lawyer), and muscles, nerves and vessels too small to have a use here.
- `whole_body.dart` in the tests of `emd_body3d` holds the full list. A part that gets lost on the way fails the test.
