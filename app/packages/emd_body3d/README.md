# The body in 3D

One view, `BodyView`, and one object that says where everything is, `BodyMotion`. Drawn live by `flutter_scene`.

```
finger, keys ──► BodyMotion (springs, heartbeat, no drawing) ──► BodyScene (the model in the engine) ──► the page
```

Six views of a woman and a man: person, muscles, bones, organs, vessels, nerves.

## Rules of the look

1. The person keeps their face in every view. A body with a smile is calm to look at, a bare skull is not.
2. Clothes stay on in the first view and in the view of the organs. The body shows no intimate detail.
3. A part that is touched comes out to the viewer and the rest turns pale. Vessels and nerves light up in their place, as they are too long.

## Rules of movement

1. Everything goes from where it is to where it belongs. No jump, no change of page between the body and a part.
2. A line of light runs from the crown to the feet and turns one view into the next.
3. It follows the finger, and any movement can be caught or turned round halfway. So these are springs, not animations with an end.
4. A part that is out turns with the body. One always knows from which side one looks at it.
5. Only the heart moves by itself, at the last pulse the person measured. No pulse, or one that cannot be right: it stays still.
6. The phone asks for less movement: everything is at its goal at once.
7. The engine sleeps while nothing moves.

`test/motion_test.dart` holds these rules.

## Rules of meaning

- An organ has its natural colour. No red or green, no score, no illness.
- The model is not checked by a clinician yet: never call it medically checked.
- The page has to show the credit line of the models: `design-system/art/body3d/README.md`, which also says how they are made.

## The engine

- `flutter_scene` is young (0.25). If the phones say no: `thermion_flutter`, then rows of pictures. The models stay the same.
- Android needs `io.flutter.embedding.android.EnableFlutterGPU` in the manifest of the app, see `apps/body_trial`.
- The skin clears per point of the picture (`skin.fmat`), so its edge is clean. It is drawn first without colour, only for depth, so that no
  fold behind it shines through.
- The files in `assets` are nets of our own kind: `lib/src/body_net.dart` reads them, `layers.py` writes them.
- `flutter_scene_generated/` is made by the build and not kept in git. Who deletes it also has to delete `.dart_tool/hooks_runner/` of the
  workspace, or the next build believes it is still there and the app cannot draw the body.
- A phone that cannot keep up gets a softer picture first (down to 70% of the points), not a slower one.
- `apps/body_trial` measures all this on a real phone: `docs/findings/body-3d.md`.
