# The body map in 3D

As of 31 December 2026 (IST). Aman approved the plan on 29 December 2026: live 3D with the free engine `flutter_scene`, three free models with a
credit line, two stages. Stage 1 is a trial app that stops for Aman's test on a Pixel 7. Nothing in the patient app has changed yet.

After the first trial app Aman asked for a body that is nicer to look at and less scary, with every organ in its true form (eyes too), and
views such as muscles, organs and bones. Completeness and looks come first. The second trial app was made from that.

After the second one Aman asked for much better characters, like those of a good animated film, and for parts that are simple in the body and
turn into the true, solid, detailed one when touched, with no person behind. The third trial app is made from that.

After the third one Aman liked the look and asked for all organs. The fourth has them, with a view of its own for the lymph system.

`docs/decisions.md` is not on this branch yet. Once both are on `main`, this goes there as a decision of its own.

## What was chosen, and why

| Question | Choice | Main reason | Cost of it |
|---|---|---|---|
| How to draw | Live 3D in Flutter, `flutter_scene` 0.25 | Free view from any side, one continuous movement from body to organ | Young engine. Every phone class has to be measured |
| If that fails | `thermion_flutter` (Google Filament), then rows of pictures | The models stay the same | More size, or fixed views only |
| Bones, muscles, vessels, organs | BodyParts3D, Japan: one measured man, carried into both figures | The only free model with everything from one body, so all parts fit each other | Credit line. She has his bones and muscles, fitted to her |
| What a woman has, tonsils, large saliva glands | Human Reference Atlas of the NIH | Measured, reviewed by organ experts, free | From another person, laid in by its neighbours |
| What neither holds | Drawn by us after the textbook: muscles of the face, nerves, lymph system, joint bands, insides of eye, ear, nose and throat ([full list](../../design-system/art/body3d/README.md)) | No free model has them under terms we can use | Has to be looked at by a clinician first of all |
| The two people | Drawn from our own text by a free picture model (FLUX.2 klein 4B), made into a net (TripoSG), painted from eight sides | Looks like an animated film, free for business use, runs on our own machine | "Shape it like me" is no longer a matter of a few numbers: a figure for each build has to be made, or this one bent |
| Two forms of each part | Simple and friendly in the body, true and detailed alone on the page | Nice to look at and exact, without a compromise between the two | 394 more files, about 23 MB |
| Less scary | The head stays in every view, the body below it turns to glass, soft colours | A smile is calm to look at, a bare skull is not | In the body the muscles of the face are not to be seen. They stand on their own page, on a pale calm head |
| Views | Person, muscles, bones, organs, vessels, nerves, lymph | One question at a time instead of all at once | Seven keys on the page |
| Small and inner parts | In the list, not in the picture | The picture stays calm | One has to search for them |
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
| Size, 31 December 2026 | about 41 MB on a phone, **four times the target**: the true forms 23, the two people with seven views 11, shaders and light of the engine 4, its code 3. Before all organs were in it was 29 |
| Pixel 7 | waits for Aman |
| A cheaper phone | none to test yet |

Ways to make it smaller, for stage 2: read a true form from our own server when its part is touched for the first time and keep it on the phone
(the simple form is there meanwhile, so nobody waits; saves 23), only one of the two people in the app, and leaving out the shaders and the picture of a
sky that this body never uses, if the engine lets us.

A browser in the cloud draws it, but without a graphics chip, so its speed says nothing.

## Stage 2, after the test

The map in the patient app with its ten parts, "Shape it like me" on the phone only, still pictures as a safety net, dark mode, large text,
Hindi, screen reader. After that: then and now (needs a history in the contract), "I don't have this one", and with a clinician first, pain
and pregnancy.
