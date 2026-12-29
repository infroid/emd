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
| `tokens.mjs` | Colours, letters, spaces, corners, shadows. `check.mjs` compares the colours with the app |
| `src/` | The parts (React, 117 of them) with their styles in `src/css/`. All five apps use the same ones |
| `previews.mjs` | What each part looks like in the design system, and when to use it |
| `apps.mjs` | Which screens stand on which page of which canvas |
| `new/` | Screens that are designed and not in the apps yet: the page "New, to review" |
| `art/` | How the 3D objects of the staff apps are made (Blender) |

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
| A part | In `app/packages/emd_ui/lib/src/parts/` and in `src/` |
| Something on a canvas, in Claude Design | Read that board first, bring the change into the app or into `new/`, then make the canvas again |
| A new screen is agreed | Build it in the app, take it out of `new/` |

**A canvas that is made again replaces the boards of the same name.** An edit made in Claude Design that is not yet in the code
would be lost, so compare the live board with the last sent one before sending.

## Good to know

- The board of a screen is as high as the whole screen, so nothing hides below the edge.
- Screens of one shape that come more than three times (24 beds, 7 prices) are drawn once, and the others lead there.
- A page with more than about 40 boards opens slowly: split it in `apps.mjs`.
- All people, numbers and medicines are made up. Clinical content still waits for a clinician, see `app/OPEN.md`.
