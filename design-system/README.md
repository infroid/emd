# The design in Claude Design

One design system and one canvas for each of the five apps, made out of the code. Nobody draws a screen twice: what stands
on a canvas is what the app shows.

```
app/ (Flutter) ──▶ design_test.dart ──▶ screens as JSON ──▶ tree.mjs ──▶ canvas.mjs ──▶ canvas of each app
      │                                                        ▲              ▲
      │ letters, objects, icons                                │              │
      └──────────────────▶ build.mjs ──▶ design system ────────┘        new/  (designed, not in the app yet)
                             ▲
             tokens.mjs, src/, BOOK.md
```

| Where | What |
|---|---|
| `BOOK.md` | The rules of the look, first page of the design system |
| `book/` | Its other sections: depth and contrast, states, forms, on a computer |
| `guide.mjs` | For each part: when to use it, what to take instead, keyboard and screen reader. Also `soon`, the list of what is not in the apps yet |
| `tokens.mjs` | Colours, letters, spaces, corners, shadows. `check.mjs` compares the colours with the app |
| `src/` | The parts (React, 124 of them) with their styles in `src/css/`. All five apps use the same ones |
| `previews.mjs` | What each part looks like in the design system |
| `pages.mjs` | The cards that show no single part: the look, every state side by side, 14 page templates |
| `cards.mjs` | Draws every card and says what is wrong with it: contrast, small targets, no focus line, a page that does not fit |
| `apps.mjs` | Which screens stand on which page of which canvas |
| `body/` | The 3D body as a picture where the app has no still one: from near, a part that is out, and a piece of it. In the app it is alive, on a canvas it cannot be. The seven views come from `app/packages/emd_body3d/assets/` |
| `new/` | Screens that are designed and not in the apps yet, one file for each app (`export const screens`). They stand on the page "New, to review". None now: all of them are in the apps. `kit.mjs` holds the short words to write one |
| `art/` | How the 3D objects are made (Blender): `set_staff.py` for the staff apps, `set_anatomy.py` for the body, `set_redrawn.py` for a few more. `sculpt.py` is the clay for soft shapes |

## Make it again

```sh
design-system/make.sh                  # all: read the screens, build the system, build the five canvases
design-system/make.sh canvases nurse   # one step, one app
```

It writes to `design-system/out/` and sends nothing. The private pages are updated from there by Claude, with
`EMD_SYSTEM` and `EMD_SYSTEM_VERSION` set to the address and version of the design system, so that a canvas knows which one it uses.

## When something is changed

| Changed | Then |
|---|---|
| A screen in the app | `make.sh`, and send the boards that differ |
| A colour, a space, a letter | In `app/packages/emd_ui/lib/src/tokens/` and in `tokens.mjs`, then `check.mjs` |
| An object | In `art/`, see below, then `dart run tool/icons.dart` in `app/` |
| A part | In `app/packages/emd_ui/lib/src/parts/` and in `src/` |
| A part that is only designed is built | Take its line out of `soon` in `guide.mjs` |
| A new part | A card in `previews.mjs`, a line in `guide.mjs`, then `check.mjs` |
| Something on a canvas, in Claude Design | Read that board first, bring the change into the app or into `new/`, then make the canvas again |
| A new screen is agreed | Build it in the app, take it out of `new/` |

**A canvas that is made again replaces the boards of the same name.** An edit made in Claude Design that is not yet in the code
would be lost, so compare the live board with the last sent one before sending.

## Make an object

The files in `art/` use `kit.py` (light, camera, simple solids), which is in `mockup/neu/art/` of PR #14 until that is merged. Python 3.13 with
`pip install bpy==5.2.6 numpy scipy scikit-image pillow`, both folders on `PYTHONPATH`:

```sh
python -c "import kit, set_anatomy; kit.render('heart', 'heart.webp', 384, 48)"   # SCULPT_COARSE=1.6 for a quick look
```

Make it 256 px wide, and look at it at 60, 44 and 32 px, on light and on dark, before it goes into `app/packages/emd_ui/assets/obj/`.

How much detail: `BOOK.md`, "Icons and objects". Teeth before and after that rule, large and on the key it sits on:

![Teeth: on the left a molar cut open in porous jaw bone, on the right a smooth molar in its gum](art/teeth.webp)

## Good to know

- One screen that is seen in several ways, such as the body with its bones, has a board for each: `ways` in `apps.mjs`, and `_ways` in
  `app/apps/patient/test/design_test.dart` says how to get there.
- The board of a screen is as high as the whole screen, so nothing hides below the edge.
- Screens of one shape that come more than three times (24 beds, 7 prices) are drawn once, and the others lead there.
- A page with more than about 40 boards opens slowly: split it in `apps.mjs`.
- All people, numbers and medicines are made up. Clinical content still waits for a clinician, see `app/OPEN.md`.
