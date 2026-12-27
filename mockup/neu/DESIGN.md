# The neumorphic material

One soft sheet, lit from the top left. Parts rise out of it or are pressed into it.
Nothing floats, nothing is outlined for decoration.

Open `index.html` through any static server, for example `python3 -m http.server` in this
folder. Add `?s=rx` for one screen, `?t=dark` for dark, `?still` to switch motion off.

## Files

| File | Holds |
|---|---|
| `app/tokens.css` | The palette, light and dark. Other files write no colour, only plain white or black and see-through light and shade |
| `app/neu.css` | The relief recipe, phone, bars, sheets, switches, grooves |
| `app/surfaces.css` | Which part is raised and which is pressed in |
| `app/layout.css`, `app/clinic.css` | Position and size only |
| `app/motion.js` | Every transition |
| `app/*.jsx` | Screens. No shadows, gradients or raw colours in here |
| `assets/obj/*.webp` | Our own 89 objects, made by `art/` (Blender, Python) |

## Relief

Four numbers describe any part. The recipe turns them into light and shade.

| Property | Meaning |
|---|---|
| `--up` | raised, 0 to 1 |
| `--dent` | pressed in, 0 to 1 |
| `--e` / `--deep` | height / depth in px |
| `--lift` | how far the whole relief is out, 0 to 1. Inherited, so one number flattens a screen |

- Raised: buttons, cards, bars. Pressed in: fields, tracks, wells, chosen options.
- A touch moves `--up` to 0 and `--dent` to 1. It does not swap two looks.
- Sheets take the focus, close with Escape and give the focus back. The page behind stays still.
- A new class that needs relief is added to the selector list at the top of `neu.css`.

## Colour

| Colour | Only for |
|---|---|
| Violet | act, chosen |
| Red | emergency, destroy |
| Amber | watch |
| Green | fine |

- Text and icons on pale parts use `--action-text`, `--accent-text`, `--warn-fg`, `--success-fg`.
  Charts and rings use `--c-violet`, `--c-red`, `--c-amber`, `--c-green`.
- Contrast: text 4.5:1, icons and field edges 3:1, in both themes.
- Shadows alone never mark a state. Chosen has an edge or a tick; fields have a 3:1 edge.
- QR codes stay dark on a light plaque in both themes.
- No red cross on white and no white cross on red, in art or UI (Geneva Conventions Act 1960, India).
  Lawyer to confirm.

## Motion

| Move | When |
|---|---|
| Ridge out | open a screen: a ridge runs from the finger, the old relief sinks, the new one rises behind it |
| Ridge home | go back |
| Slab | a sheet lifts out of the bottom edge while the page goes flat |
| Roll | tab wells and switch knobs roll along their groove |

One wave lasts 720 ms. With "reduce motion" on, every move becomes a short fade.

## Two screens are not ours to paint

`waBook` and `waFollow` show WhatsApp chats in our palette so the set reads as one.
The real app draws its own colours; only our words and buttons carry over.
