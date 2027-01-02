# The body map in 3D

As of 1 January 2027 (IST). Aman approved the plan on 29 December 2026: live 3D with the free engine `flutter_scene`, three free models with a
credit line, two stages. Stage 1 was a trial app, four builds of it. On 31 December Aman asked for the final app of each person on the Pixel 7
instead of trial apps, so the body went into the patient app before a run on a phone was reported. The trial app is gone (last at commit be587a4).

After the first trial app Aman asked for a body that is nicer to look at and less scary, with every organ in its true form (eyes too), and
views such as muscles, organs and bones. Completeness and looks come first. The second trial app was made from that.

After the second one Aman asked for much better characters, like those of a good animated film, and for parts that are simple in the body and
turn into the true, solid, detailed one when touched, with no person behind. The third trial app is made from that.

After the third one Aman liked the look and asked for all organs. The fourth has them, with a view of its own for the lymph system.

After the run on the Pixel 7 (build 7) Aman found the body view "fantastic", but of use only if it is used fully: zoom and choosing a part
matter, a part that is not there cannot be touched, and it has to be medically right. From that came: fingers go near and a small part wins over a
large one beside it, 731 pieces that can be touched on the pages of 161 parts, the parts still missing from the full list, and
[a page on accuracy](body-accuracy.md) with sources, sizes beside published ones and questions for a clinician.

Aman decided on 1 January 2027: the outer sex organs are in now, found by search only, never on the figure. Pregnancy waits for a clinician and a
lawyer.

`docs/decisions.md` is not on this branch yet. Once both are on `main`, this goes there as a decision of its own.

## What was chosen, and why

| Question | Choice | Main reason | Cost of it |
|---|---|---|---|
| How to draw | Live 3D in Flutter, `flutter_scene` 0.25 | Free view from any side, one continuous movement from body to organ | Young engine. Every phone class has to be measured |
| If that fails | `thermion_flutter` (Google Filament), then rows of pictures | The models stay the same | More size, or fixed views only |
| Bones, muscles, vessels, organs | BodyParts3D, Japan: one measured man, carried into both figures | The only free model with everything from one body, so all parts fit each other | Credit line. She has his bones and muscles, fitted to her |
| What a woman has, tonsils, large saliva glands | Human Reference Atlas of the NIH | Measured, reviewed by organ experts, free | From another person, laid in by its neighbours |
| What neither holds | Drawn by us after the textbook: muscles of the face, nerves, lymph system, joint bands and gliding sacs, insides of eye, ear, nose and throat ([full list](../../design-system/art/body3d/README.md)) | No free model has them under terms we can use | Has to be looked at by a clinician first of all |
| The two people | Drawn from our own text by a free picture model (FLUX.2 klein 4B), made into a net (TripoSG), painted from eight sides | Looks like an animated film, free for business use, runs on our own machine | "Shape it like me" is no longer a matter of a few numbers: a figure for each build has to be made, or this one bent |
| In the patient app | One page: body, seven keys, and below it what to ask about. A part comes out on the same page, its values stand below it | One movement from body to value, no page in between | |
| Phones that cannot draw it | A still picture of each view, whose parts can be touched. It also stands there while the body is read | Nobody waits before an empty page | 1.4 MB |
| Two forms of each part | Simple and friendly in the body, true and detailed alone on the page | Nice to look at and exact, without a compromise between the two | 420 more files, about 13 MB |
| Less scary | The head stays in every view, the body below it turns to glass, soft colours | A smile is calm to look at, a bare skull is not | In the body the muscles of the face are not to be seen. They stand on their own page, on a pale calm head |
| Views | Person, muscles, bones, organs, vessels, nerves, lymph | One question at a time instead of all at once | Seven keys on the page |
| Small and inner parts | In the list, not in the picture. A touch on the part over them offers them too ("Also here") | The picture stays calm | One more touch |
| Pieces of a part, such as the eight bones of the wrist | No files of their own: the true form knows which triangle belongs to which piece | Each can be touched and has a name, at almost no size | About one in four is told apart by a rule or a colour of ours |
| Outer sex organs | Search finds them, they open alone, in plain clay | Complete, without surprising anyone | Who does not search does not know that they are there |
| Whose body | As the person gave their sex. Signing up does not ask for it, so the page asks once, "Which body shall we show?", and keeps the answer on the phone only | Before, everyone who had not said it met the woman's body (seen on the Pixel 7 with the sample person Aarav) | One more tap, once |
| Going near | The lens goes near, not the eye: the body does not bend at the edges | A bone of the ear fills the page | |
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
| Size, 31 December 2026 | the Android file of the patient app went from 45 to 70 MB: about 25 MB, **two and a half times the target**. True forms 11, the two people with seven views 5, still pictures 1.4, shaders of the engine 3.4, its code about 4 (for two kinds of processor). Before the new file format the body alone was 34 |
| New file format | all 410 nets read back and compared: places, corners and colours are the same. Reading all of them takes 2.2 s instead of 0.8 s on the computer in the cloud, one view a small part of that |
| Pixel 7, build 7, 1 January 2027 | about 90 pictures a second in all views (the most its screen shows), stays cool, no crash, 544 MB of memory, 375 of it graphics. Counted from the code, the nets of one figure take about 41, the picture on it 21, what the engine draws into up to 220: the last is now given back when another page lies over the body. Flaws in the look (a patch in the hair, streaks, a loose collar) are repaired |
| Reach of a finger, 1 January 2027 | counted in a test, for all 630 parts of the woman and 624 of the man and from as near as one can go: each is met by a finger or offered beside the part over it (153 of them). All 744 pieces on the pages of the parts are met too. Not tried with many real fingers yet |
| Pixel 7, build 11, 2 January 2027 | 22 parts opened, the heart six times and the liver three: none turns grey. 90 pictures a second while turning. On the Body map 604 to 625 MB of memory from the 5th part to the 22nd, so it does not grow. **Open:** Home takes 424 MB before the first visit to the Body map and keeps about 650 after it. It does not give that back, and five visits do not add to it. Cause not looked for yet |
| Not measured yet | pinching with two fingers, and battery while Home stays open (the heart beats at up to 30 pictures a second) |
| A cheaper phone | none to test yet |

Ways to make it smaller still: read a true form from our own server when its part is touched for the first time and keep it on the phone (the
simple form is there meanwhile, so nobody waits; saves 11, but needs the internet), only one of the two people in the app, and leaving out the
shaders that this body never uses, if the engine lets us.

A browser in the cloud draws it, but without a graphics chip, so its speed says nothing.

## Next

- In the patient app since 31 December 2026: both people, seven views, dark mode, large text, Hindi (draft), words for a screen reader, search
  for every part, still pictures as a safety net. Build 7 ran on a Pixel 7. What was added on 1 January 2027 has been seen in a browser and in
  tests only.
- After a look on real phones: "Shape it like me" on the phone only, then and now (needs a history in the contract), "I don't have this one",
  and with a clinician first, pain and pregnancy.
