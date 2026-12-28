# The look of the app: flat and glass

White cards on a soft off-white page. Large, bold numbers. A calm blue for what you can do. Glass only on the
few things that float over the page. Nothing is decorated: size, weight and space say what matters.

It shows the same 90 screens as [`../neu`](../neu/DESIGN.md). The screens and everything they do are loaded from
there, so no feature can be missing in one look and present in the other. This folder holds only the look.

Open it from the `mockup` folder, because it reads both: `cd mockup && python3 -m http.server`, then `/flat/`.
Add `?s=rx` for one screen, `?t=dark` for dark, `?still` to switch motion off.

## The ten rules

1. **Three layers, no more.** *Page*: off-white, never raised. *Card*: white, one small shadow. *Glass*: only what
   floats. A card never lies in a card, and a sheet is a card already.
2. **Glass is for seven things:** top bar, tab bar, button bar, message bar, sheet, menu and pop-up message. It is
   at least 86% solid, so words on it are readable whatever is behind. Never on a card, a list or a button.
3. **Numbers are read first.** The one number a screen is about is 52 px. A reading in a list is 20 px, larger than its
   name; other values are 17 px and bold. All digits are equally wide, so they line up and do not jump when they change. The unit is smaller and grey.
4. **Seven text sizes, one font.** 52 the number, 28 page, 20 title and reading, 17 heading, 16 text, 14 support,
   12 only under the tab icons. No capitals, no labels above titles.
5. **One question a screen, one filled button.** The second thing to do is grey, the third is a word.
6. **Colour has a job.** Blue: act, or chosen. Amber: keep an eye on this. Red: emergency, overdue, destroys
   something. Green: only the tick right after something worked. When all is well there is no colour.
7. **Every press answers within a tenth of a second,** and everything that worked says so. See the table below.
8. **Space, not lines.** 20 at the sides, 16 inside a group, 28 between groups. No hairlines between rows.
   The only outline is the edge of a field, because it has to be found.
9. **Never by colour alone.** Chosen also has a tick, a filled icon or another ground, a warning has a word.
10. **It works for everyone.** Text 4.5:1 or better, field edges and signs 3:1, targets 44 px (seven days in a row may be 36 wide), a 3 px ring on what has
    the keyboard, never hidden under a bar. Less motion, less transparency and more contrast are followed when the
    phone asks for them.

`node check.mjs` opens every screen and fails the ones that break the countable rules. Run it with `--dark`,
`--size 320x640` and `--focus` too. Allowed before scrolling: 6 cards, 1 filled button, 115 words, 4 amber or red words.

## Colour

Contrast is measured, light / dark. Every value is in `app/tokens.css`, and no other file here holds a raw colour.

| Token | Light | Dark | For | Contrast |
|---|---|---|---|---|
| `--bg` | `#F8FAFC` | `#0C1322` | page | |
| `--card` | `#FFFFFF` | `#18223A` | card | |
| `--fg` | `#0F172A` | `#F1F5F9` | text | 17 / 17 on the page |
| `--muted` | `#475569` | `#B3C0D2` | support text | 7.6 / 8.6 on a card |
| `--action` | `#1F5FD6` | `#2F6BE0` | filled button, chosen | 5.7 / 4.9 with white words |
| `--mark` | `#1F5FD6` | `#9CC0FF` | your own value on a ring, bar or line | 3.1 / 3.0 against the target behind it |
| `--band` | `#A5BFEE` | `#4668A8` | the target | always with the target in words |
| `--action-text` | `#1A50B6` | `#9CC0FF` | words you can press | 7.3 / 8.6 on a card |
| `--amber-text` | `#8A4B08` | `#F9CB77` | keep an eye on this | 6.8 / 10.4 on a card |
| `--red-text` | `#B01B1B` | `#FFA3A3` | overdue, destroys | 7.0 / 8.3 on a card |
| `--edge` | `#7888A0` | `#7C8CA6` | edge of a field, a switch that is off | 3.6 / 4.6 on a card |

## Feedback

| State | What you see | Where |
|---|---|---|
| Rest | filled, grey or a word | `.btn`, `.key`, `.pill` |
| Pressed | shrinks to 97% and gets darker, in 90 ms. A row turns grey | everything you press |
| Chosen | filled with a tick (`Pills`, `.tick`), or a raised or tinted ground and bolder words (`MSeg`, tab bar) | everything you choose from |
| Pulled | a sheet follows the finger on its handle and closes. A tap on the handle, on the page behind, or Escape does the same | `BottomSheet` |
| More below | the text fades out above the buttons, under a thin line | long sheets |
| Not yet | half as strong as a grey button that works, and the words say what is missing: "Pick a doctor first" | `:disabled` |
| Acts at once | the name of the row is blue. A row that opens something has an arrow instead | `.row` |
| Waiting | a ring that turns, or grey bars in the shape of what comes. After 2.4 seconds it says that it is slow | `StateLoading`, `.spin` |
| Switched | the knob slides over, a 12 ms buzz | `MSwitch`, `MCheck`, a picked row |
| Worked | a green tick draws itself, one line says what happened, a 12 ms buzz. A dose taken shows it in the dial on Home, where you were looking | `MToast`, `Done`, `Dial` |
| Failed | what went wrong, what to do now, two buzzes | `MToast`, `StateError`, `.field.error` |
| Held | the ring round SOS fills for 3 seconds, one buzz a second. Letting go cancels | `SosBig` |

The buzz works in Android browsers. Safari on iPhone does not offer it to web pages, so nothing depends on it.
The real iPhone app should use the system haptics instead.

## Motion

Movement says where you are, and nothing bounces.

| Move | Time | When |
|---|---|---|
| Page in from the right, the old one steps back | 300 ms, 260 back | open, back |
| Fade | 200 ms | between tabs, because neither is deeper |
| Sheet up from its edge | 320 ms, 200 down | sheet |
| Drop from the top | 200 ms | message |
| Shrink | 90 ms | press |

For 350 ms after a page or sheet opens, the second tap of a double tap is ignored.

## Files

| File | Holds |
|---|---|
| `app/tokens.css` | every colour, size and timing, light and dark |
| `app/base.css` | the phone, the glass recipe, bars, tab bar, switch, segments, sheet, menu, message, focus |
| `app/kit.css` | every part a screen is built from |
| `app/motion.js` | every movement and the buzz |
| `app/art.jsx` | our own pictograms in two flat tones, drawn as vectors |
| `app/parts.jsx` | the seven parts that need other markup here: tab bar, button bar, message, dial, SOS, tick, body figure |
| `landing/` | the landing page in this look, see below |
| `check.mjs`, `serve.mjs` | the check, and the small server and browser it shares with `landing/shots.mjs` |
| `../neu/app/*.jsx` | the screens, the shared parts, the sample data. Change a feature there, once |

The parts, page types and the rules for words are the same as in [`../neu/DESIGN.md`](../neu/DESIGN.md#parts), and so
are its fixed points (QR codes, no red cross, "above target" is not a diagnosis). They are not repeated here.

A new part goes into `kit.css` first and is used by a screen second. If it only makes sense in one look, it is wrong.

## Landing page

`landing/` has the words of [`../../site`](../../site) and the same behaviour, in this look. The live page in `site/` is not touched.
Open it from the root of the repo, because it takes the logo and the font from `site/assets`: `python3 -m http.server`, then
`/mockup/flat/landing/`. After a change to the app, `node landing/shots.mjs` takes the pictures of the phone again.

To make it the live page: copy `landing/` over `site/`, put `app/tokens.css` beside it, and shorten the paths that start with
`../../../site/` and `../app/`. A push of `site/` to `main` publishes, so the owner decides when.

## Drawn from

The request for this look: flat with subtle elevation, high-opacity glass on floating parts only, accessible type,
clear feedback. Checked against it: the design data and rules of `ui-ux-pro-max` (calm blues, 44 px, press feedback within
100 ms, blur only on what can be dismissed, one main action, at most 5 tabs), the anti-pattern list of `impeccable`
(no glass cards, no hairline with a wide shadow, no bounce) and WCAG 2.2 AA.

Not taken: teal as the accent, because white words on it fail contrast; gradients; a border and a shadow on the same card.
