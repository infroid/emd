# The 3D body

Makes the twelve files in `app/packages/emd_body3d/assets`: a woman and a man, each as person, muscles, bones, organs, vessels and nerves.
About 460 parts per figure that can be touched, each with a plain and a medical name. Shape and place come from measured models. Softness,
colour and light come from us, so it is calm to look at.

**No clinician has looked at it yet.** Never call it medically checked (`app/OPEN.md`).

## Sources

| Part | Source | Licence |
|---|---|---|
| Bones, muscles, vessels, most organs: one measured man | [BodyParts3D](https://dbarchive.biosciencedbc.jp/en/bodyparts3d/) 4.0 (DBCLS) | CC BY 4.0 |
| Womb, tubes, ovaries, vagina, milk glands, shape of her hip bones, tonsils, large saliva glands | [Human Reference Atlas](https://humanatlas.io) (HuBMAP, NIH), united body v1.9 | CC BY 4.0 |
| The two people | [Anny](https://github.com/naver/anny) (Naver Labs). Never its part "smplx", that one is not for commercial use | Apache-2.0, shapes CC0 |
| What no free model holds | drawn by us after the textbook, see below | ours |

The app has to show the credit line: `bodyCredit` in `emd_body3d`.

**Drawn by us:** lungs, thyroid, inner ear, broad back muscle, straight belly muscle, temple and chewing muscles, spinal cord, the nerves of
spine, ribs, arms and legs, vagus and phrenic nerve, and the neck vessels between thyroid and skull. The nerves run along the bones and
arteries that textbooks name as their neighbours. They show the way, not every branch.

## Make it again

Python 3.13 with `bpy`, `embreex`, `libigl`, `scipy`, `scikit-image`, `pillow`, `anny` and `torch`.

```
./fetch.sh models                    710 MB, only the first time
   │
pieces.py models work                the measured man, and his bones, muscles and vessels with fewer triangles
   │
fit.py work                          lays the net of Anny on his skin
   │
person.py work                       the two people: face, hair, clothes
   │
organs.py models work ─ drawn.py models work        soft clay, still inside the man
   │
layers.py models work ../../../app/packages/emd_body3d/assets        carries all of it into both figures
   │
look.py work sheet sheet.png         the six views from the front, the side and the back, with the light of the app
look.py work tabs ../../../app/apps/body_trial/assets/views          the pictures on the keys
```

Start each with `python -I`. One figure and one layer only: `python -I layers.py models work out f organs`.

- One man is carried into both figures (`carry.py`): his skin says where each place of the body goes, and everything between follows.
- Straight bones are carried as a whole and stay straight. Vessels are carried by their middle line and stay round.
- The band of the thigh and the heel tendon are made again as one smooth sheet (`band` in `pieces.py`): as measured, their two sides cross.
- The light stands three times, with the same numbers: `light` in `look.py`, `clay.fmat` and `skin.fmat` in the app. Where the skin clears
  stands twice: `cleared` in `look.py` and `skin.fmat`. Change all of them.
- Do not name a file here `warp.py`: Anny needs a library of that name.

## What differs from life

- She has his bones and muscles, fitted to her. Only the shape of her hips is her own.
- The eyes are about 1 to 2 mm larger in radius than measured, as the friendly face has larger eyes. The front teeth stand 5 mm further back.
- Thin nerves are thicker, so that one sees them on a phone.
- Missing: muscles of the face, lymph nodes of arms and legs, small nerves. No free model holds them.
- Not in the picture unless asked for: milk glands and testicles, they stand in the list. The outer sex organs are left out.
