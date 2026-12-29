# The 3D body

Makes `body_f.glb` and `body_m.glb` for `app/packages/emd_body3d`: a calm figure with its organs in place, about 150,000 triangles and
3.3 MB each. Shape and place come from measured models. Softness, colour and light come from us.

**No clinician has looked at it yet.** Never call it medically checked (`app/OPEN.md`).

## Sources

| Part | Source | Licence |
|---|---|---|
| Heart, vessels, lungs, windpipe, voice box, liver, pancreas, spleen, kidneys, bladder, bowel | [Human Reference Atlas](https://humanatlas.io) (HuBMAP, NIH), united body v1.9 and four organ files, one woman and one man | CC BY 4.0 |
| Brain | Allen Human Reference Atlas in 3D, as part of the same files | CC BY 4.0, the terms of the scan behind it are still to be checked |
| Stomach of both, gallbladder of the woman | [BodyParts3D](https://dbarchive.biosciencedbc.jp/en/bodyparts3d/) 4.0 (DBCLS) | CC BY 4.0 |
| Figure | [Anny](https://github.com/naver/anny) (Naver Labs). Never its part "smplx", that one is not for commercial use | Apache-2.0, shapes CC0 |

The app has to show the credit line. It is `CREDIT` in `make.py` and also stands in each `.glb`.

## Make it again

Python 3.13 with `bpy`, `embreex`, `libigl`, `scipy`, `scikit-image`, `pillow`, `anny` and `torch`.

```
./fetch.sh models                    # 760 MB, only the first time
python -I sources.py models work     # keeps only what is needed
python -I figure.py work             # the two figures
python -I make.py work out           # about 90 seconds, then copy out/*.glb to app/packages/emd_body3d/assets
python -I sheet.py work out sheet.png    # ours beside the measured model, from the front, the side and the back
python -I look.py out/body_f.glb one.png see=1 turn=30     # one picture, drawn with the same light as in the app
```

- One organ only, while working on it: `python -I make.py work out f heart`.
- `make.py` says for every organ how far it lies under the skin. Less than 4 mm shows through: change the tables `FIT` and `HEAD_DROP`.
- The light stands three times, with the same numbers: `light` in `look.py`, `clay.fmat` and `skin.fmat` in the app. Change all three.

## What differs from the measured models

- The measured woman and man are heavier than our figure, so their organs are drawn in a little: see `FIT`.
- Thin things are thicker than in life, such as the ureters and the vessels on the heart, so that one sees them on a phone.
- The stomach comes from another person. It lies between the same neighbours, off by 1 to 3 cm there.
- Left out: bones, muscles, nerves, glands, and the inner sex organs. The figures have no face and no intimate detail.
