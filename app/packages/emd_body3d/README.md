# The body in 3D

An app puts a `BodyStage` on its page and keeps one `BodyMotion`, which says where everything is. Drawn live by `flutter_scene`.

```
finger, keys ──► BodyMotion (springs, heartbeat, no drawing) ──► BodyScene (the model in the engine) ──► BodyView ──► BodyStage ──► the page
                                                                                          still picture ──────────────┘
```

- `BodyStage` shows a still picture at once. The living body takes its place as soon as it is ready. Where it cannot be drawn, the picture stays,
  its parts can still be touched, and `instead` stands for a part that is out. Tests have no graphics, so they always see the pictures.
- Without the words `closer` and `further` the stage is a glance, as on Home: one view, no keys, no pinch, and only the files of that view are read.
  A touch beside every part calls `onTouch(null)`.
- `BodyMark`: a part that has something to say. It has words for a screen reader, and an amber dot when there is something to ask a doctor about.
- `BodyChoice` asks whose body to show, where nobody has said it.
- `BodyPlace` names a part before any file is read: view, name, side. `BodyMotion.ask(place)` goes there as soon as it can.
- `BodyTouch` says what a finger means, `BodyDetail` is a piece of a true part: one of the eight bones of the wrist, a chamber of the heart.
- `namesHi` and `detailsHi`: the names of all parts and details in Hindi, a draft.

Seven views of a woman and a man: person, muscles, bones, organs, vessels, nerves, lymph. Every part has two forms:

| | In the body | Alone on the page |
|---|---|---|
| Looks | simple, round, glossy, a little nicer than true | true: as measured, in fine detail, wet or dry like the real tissue |
| Is there for | finding it, liking to look at it | looking at it closely, from all sides |

## Rules of the look

1. The person keeps their head and face in every view. A body with a smile is calm to look at, a bare skull is not.
2. Where one looks inside, the body below the neck turns to glass: a soft far side, a bright rim, and the parts in clear colours between.
3. The body shows no intimate detail, dressed or as glass.
4. A true part stands alone and is solid. No person behind it, nothing shines through. Only a thin one, such as a nerve, has its bones beside
   it, pale and just as solid (`BodyPart.room`), and what is best seen from the side turns to it on the way (`BodyPart.stand`).
5. Small and inner parts are `hidden`: they stand in the list and not in the picture. `test/whole_body.dart` holds the full list.
6. The outer sex organs are `quiet`: never on the figure, never met by a finger, never offered beside another part. Who searches for them finds
   them, alone on the page, in plain clay.

## Rules of movement

1. Everything goes from where it is to where it belongs. No jump, no change of page between the body and a part.
2. A line of light runs from the crown to the feet and turns one view into the next.
3. A part that is touched comes to the viewer while the person fades. Then a line of light turns it from its simple into its true form. On the
   way back it turns simple first and then goes home. One thing after the other.
4. It follows the finger, and any movement can be caught or turned round halfway. So these are springs, not animations with an end.
5. The body turns under the finger and comes to rest at the front, a side or the back. A part that is out turns with it.
6. Only the heart moves by itself, at the last pulse the person measured. No pulse, or one that cannot be right: it stays still.
7. The phone asks for less movement: everything is at its goal at once.
8. The engine sleeps while nothing moves.

9. Two fingers go nearer, as near as a small bone of the ear. The place between the fingers stays under them, and the body turns round it. One
   finger turns the body, and when one is near it also moves it up and down. There is a key for each, for one hand and for who cannot pinch.

`test/motion_test.dart` holds these rules.

## What a finger means

1. The part right under it. A finger covers about 30 points of the page, so a part smaller than that wins over a large one beside it, and where
   nothing lies right under the finger, the nearest part is meant.
2. What else lies there, in it, before it or behind it, comes along (`BodyTouch.here`): so a hidden part can be reached from the one over it.
3. On the page of a part, a finger lights one detail of it and tells its name. A name chosen from the row turns the part until one sees it.

`test/touch_test.dart` holds these rules.

## Rules of meaning

- Colours tell parts apart, or are those of life. No red or green for good or bad, no score, no illness.
- The model is not checked by a clinician yet: never call it medically checked.
- The page has to show the credit line of the models: `design-system/art/body3d/README.md`, which also says how they are made.

## The engine

- `flutter_scene` is young (0.25). If the phones say no: `thermion_flutter`, then rows of pictures. The models stay the same.
- Android needs `io.flutter.embedding.android.EnableFlutterGPU` in the manifest of the app, iOS `FLTEnableFlutterGPU` in `Info.plist`, see
  `apps/patient`. The workspace says which app the shaders are made for (`shader_variants_app` in `app/pubspec.yaml`).
- Six materials: `person` (one picture, the light is in it already), `glass_far` and `glass` (drawn before and after the parts), `clay` (the simple
  parts), `tissue` (the true ones: its fine skin is worked out for every dot, so it stays sharp however close one comes).
- The files in `assets` are nets of our own kind: `lib/src/body_net.dart` reads them, `pack.py` writes them. They tell the way from triangle to
  triangle, so that most of a net can be foretold: half the size, the same shape.
- `assets/stills`, `assets/views` and `lib/src/still_places.dart` are taken from the nets. Make them again when a net changes:
  `design-system/art/body3d/README.md`.
- A true form is read when its part is touched, while it flies. The last three stay in memory. If one is missing, the simple form stays.
- `flutter_scene_generated/` is made by the build and not kept in git. Who deletes it also has to delete `.dart_tool/hooks_runner/` of the
  workspace, or the next build believes it is still there and the app cannot draw the body.
- A phone that cannot keep up gets a softer picture while the body moves (down to 55% of the points each way), not a slower one. At rest every
  point is drawn. This is ours (`BodySharpness`): the engine's own rule took our rest between two pictures for a slow phone.
- What the engine draws into is the largest piece of memory: up to 60 bytes for each point of the screen, for two pictures on their way
  (counted from its code, not measured). When another page lies over the body, it is given back.
- What is measured and what is not: `docs/findings/body-3d.md`.
