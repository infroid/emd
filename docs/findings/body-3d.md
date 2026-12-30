# The body map in 3D

As of 30 December 2026. Aman approved the plan on 29 December 2026: live 3D with the free engine `flutter_scene`, three free models with a
credit line, two stages. Stage 1 is a trial app that stops for Aman's test on a Pixel 7. Nothing in the patient app has changed yet.

After the first trial app Aman asked for a body that is nicer to look at and less scary, with every organ in its true form (eyes too), and
views such as muscles, organs and bones. Completeness and looks come first. The second trial app is made from that.

`docs/decisions.md` is not on this branch yet. Once both are on `main`, this goes there as a decision of its own.

## What was chosen, and why

| Question | Choice | Main reason | Cost of it |
|---|---|---|---|
| How to draw | Live 3D in Flutter, `flutter_scene` 0.25 | Free view from any side, one continuous movement from body to organ | Young engine. Every phone class has to be measured |
| If that fails | `thermion_flutter` (Google Filament), then rows of pictures | The models stay the same | More size, or fixed views only |
| Bones, muscles, vessels, organs | BodyParts3D, Japan: one measured man, carried into both figures | The only free model with everything from one body, so all parts fit each other | Credit line. She has his bones and muscles, fitted to her |
| What a woman has, tonsils, large saliva glands | Human Reference Atlas of the NIH | Measured, reviewed by organ experts, free | From another person, laid in by its neighbours |
| What neither holds | Drawn by us: lungs, thyroid, inner ear, four muscles, spinal cord, main nerves | No free model has them | Has to be looked at by a clinician first of all |
| Figure | Anny, with a friendly face, hair and light clothes | Both sexes, all adult builds for "Shape it like me" | Cannot be drawn with the organs of the same person |
| Less scary | The face stays in every view, the body around the parts is warm glass, soft colours | A smile is calm to look at, a bare skull is not | The muscles of the face cannot be shown, and no free model has them |
| Views | Person, muscles, bones, organs, vessels, nerves | One question at a time instead of all at once | Six keys on the page |
| Not used | Z-Anatomy | It would make our models share-alike | |
| Paid services such as BioDigital | No | Price on request, page views limited, their look | |

How the models are made and what differs from the measured ones: [`design-system/art/body3d`](../../design-system/art/body3d/README.md).
Rules of movement and meaning: [`app/packages/emd_body3d`](../../app/packages/emd_body3d/README.md).

## What counts as good

These limits are targets, not measurements.

| | Pixel 7 | A phone around ₹10,000 to ₹15,000 |
|---|---|---|
| Smooth: 95 of 100 pictures come in time | 60 a second | 30 a second, or it falls back to still pictures |
| Longest wait for a picture | under 50 ms | under 100 ms |
| First picture | within 1 second | within 2.5 seconds |
| After 3 minutes | not slower | not slower |
| Size it adds to the app | under 10 MB | the same |
| The person says | "This feels right" | |

## Measured

| What | Result |
|---|---|
| Size, 30 December 2026 | about 16 MB on a phone, **over the target**: the two bodies with six views 9, shaders and light of the engine 4, its code 3 |
| Pixel 7 | waits for Aman |
| A cheaper phone | none to test yet |

Ways to make it smaller, for stage 2: only the views of one body in the app and the rest when asked for, and leaving out the shaders and the
picture of a sky that this body never uses, if the engine lets us.

A browser in the cloud draws it, but without a graphics chip, so its speed says nothing.

## Stage 2, after the test

The map in the patient app with its ten parts, "Shape it like me" on the phone only, still pictures as a safety net, dark mode, large text,
Hindi, screen reader. After that: then and now (needs a history in the contract), "I don't have this one", and with a clinician first, pain
and pregnancy.
