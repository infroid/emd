# The look of the app: one sheet, one thing

Soft neumorphism, made for reading at a glance. The whole app is one sheet of soft material lit from
the top left. A screen asks or answers **one** question. The answer is large, everything else is quiet.
**Show it, then name it.** A dial, a face, an object or a line does the telling, one to three words give it a name.

Open `index.html` through any static server, for example `python3 -m http.server` in this folder.
Add `?s=rx` for one screen, `?t=dark` for dark, `?still` to switch motion off.

What every screen must be able to do, and what moved or was left out, is in [`FEATURES.md`](FEATURES.md).

## The ten rules

1. **One question a screen, one hero, one filled button.** The hero is a dial, a big number, a person or a
   sentence. If two things compete, one of them moves a tap deeper.
2. **Relief is for what you touch, or the one thing you read.** At most 6 raised parts before you scroll. A
   group of keys counts as one. Never a raised card inside a raised card.
3. **Things you know by sight stand side by side, things you know by name stand in a list.** Medicines, readings, body
   parts, kinds of record: `Rings` or `Keys big`. People, visits, bills: one `Slab` with flat rows, each with a face, an
   object or a date in front. No lines between rows, no box around a row.
4. **Six text sizes, one font.** 48 the number, 28 page, 20 title, 17 heading, 16 text, 14 support, and 11.5 only
   under the tab icons. Weight 500 for text, 600 for names, 700 for titles, 800 for the large number.
   No capitals, no coloured labels above titles.
5. **When all is well there is no colour.** Violet means act or chosen. Amber means keep an eye on this. Red
   means emergency, overdue or destroys something. "Normal", "Verified", "Active" need no badge and no green tick.
6. **An object stands for one thing, everywhere** (see "Objects"). It takes the place of words, it is never there
   only to decorate. Line icons, in ink, are for actions and for small signs next to a word. Both follow "How an icon is made".
7. **Space instead of boxes.** 24 at the sides, 16 inside a group, 32 between groups.
8. **The second thing is one tap deeper.** It goes into a sheet, a menu, or "More". Nothing is lost, it is only
   not shown at once. Every sheet has a way out. An empty page says why and offers one next step.
9. **Few, plain words.** At most 45 on a page before scrolling, 60 where someone gives consent or a doctor signs. No
   sentence over 14 words. A second line under a name only when it changes what you do next. If a picture, a number or the
   title already says it, leave it out. Write "Ends in 7 days", not "Consent expiry · 7d". Commas join small facts.
   **Never cut:** what is not confirmed yet, call 112, who sees what until when, name, amount and time of a dose, "not checked".
10. **Never by shadow or colour alone.** Chosen has a tick or a word. Text has 4.5:1 contrast, field edges are
    visible, every target is 44 px or more, focus has a 3 px ring, and reduced motion becomes a short fade.

`node check.mjs` opens every screen and fails the ones that break the countable rules.
Allowed before scrolling: 6 raised parts, 6 pressed parts, 1 filled button, 45 or 60 words (chat messages and the letters of the week do not count),
14 words in one sentence, 4 amber or red words. And there has to be something to look at.
It also measures contrast on the real pixels (words 4.5:1, edges of fields, switches and ticks 3:1), the size and name of
every target, and words that are cut off. Options: `--dark`, `--size 320x640`, `--focus` (walk with the Tab key),
`--wait 1800` (for a screen that changes by itself), `--click '<selector>'` (open a sheet first).

## Every press answers

| State | What people see |
|---|---|
| Pressed | the part goes down within a tenth of a second |
| Chosen | sunk or filled, and a tick or a violet word |
| Not yet | flat and grey, and the words next to it say what is missing |
| Waiting | a bead rolls in its groove, and a line says what for |
| Worked | the tick draws itself once and a sentence says what happened. A dose shows "Taken" on the dial, where the finger was |
| Called off | its own icon and a sentence that says what did not happen. No tick, that is for what worked |
| Failed | red words with what to do next |
| Holding SOS | the ring fills in 3 seconds, letting go cancels. The next screen ignores the finger that is still down |

A buzz goes with taking a dose, a switch, a tick and every second of holding SOS. Only a failure buzzes twice.

A sheet closes by a pull or a tap on its handle, a tap beside it, Escape, or its own button. The keyboard then goes back to
where it was.

## Small phones and settings

- Under 360 px wide the sides are 16 instead of 24. Under 780 px high the hero shrinks, and once more under 700, so the
  words under it stay in view, above all in an SOS: from 640 px high it always shows who was told.
  `--safe` keeps the bars clear of the home line of the phone.
- Large text: the sizes are in rem and follow what a person has set. At 130 % rings go from three to two side by side, times
  to two in a row, and a choice breaks into two lines. Never fix a width around words.
- Hindi: `hi: true` in `main.jsx` names the screens that speak it. They carry `lang="hi"`, which sets the letters less tight, and
  their Back, Close and steps speak Hindi too (`Tongue` in `ui.jsx`).
- More contrast: grey words turn to ink and every raised part gets an edge. Forced colours: every button has a border.
- Less motion: pages and sheets fade.

## Files

| File | Holds |
|---|---|
| `app/tokens.css` | Palette light and dark, type sizes, spacing, timings. `neu.css` and `kit.css` add only a few shades for pressed and red parts |
| `app/neu.css` | The material, the phone, tab bar, switch, segments, sheets, menus, messages, focus |
| `app/kit.css` | Every part a screen is built from |
| `app/ui.jsx`, `app/kit.jsx` | The parts as components |
| `app/states.jsx` | Loading, empty, error, offline, no permission, old data |
| `app/motion.js` | Every movement |
| `app/screens_*.jsx` | Screens. They place parts and add no look of their own: no new class, `style` only for a size |
| `assets/obj/*.webp` | Our own objects. `art/render.py` makes them (Blender, Python) from `art/set_*.py` |
| `assets/icons/` | Our own line icons: a font for the web and one for Flutter, their names in `icons.css` and `icons.json`. `art/line.py` writes all of it |
| `check.mjs`, `../checks.mjs` | The check, and the server and measurements it shares |
| `../shots.mjs` | Takes the pictures of the app for the landing page in `site/` |

## Page types

| Type | Shape | Example |
|---|---|---|
| Glance | hero dial or number, small dials or one slab under it | `home`, `vitals`, `rxDetail` |
| Shelf | things side by side, each with its ring or object | `rx`, `ehr`, `specialties`, `profile` |
| List | search if long, one or two slabs, a face, object or date in front of each row | `docResults`, `appointments` |
| Hand over | who gives, what, who gets it, until when, as a picture (`Way` and `Keys big`) | `abhaConsentReq`, `share` |
| Detail | who or what, a few facts, one slab, button in the foot | `docProfile`, `labDetail` |
| Step | one choice or a few fields, button in the foot | `booking`, `share` |
| Moment | one object in a dish, one title, one sentence | `bookingDone` |
| Sheet | title, one short middle, buttons at the end | `LogSheet`, `MedConfirmSheet` |

## Parts

- **Top:** `MLargeHead` on the five tab pages, `MHeader` with `MBack` elsewhere, at most one `MIconBtn` on the right.
- **Hero:** `Dial` (parts, value, or gauge with a target), `Big` with `Range`, `Who` with `Facts`, `Way`, `Moment`, `<h2 className="say">`.
- **Side by side:** `Rings` (small dials: a number, an object or a face in a ring that says how much), `Keys` and `Keys big` (to press),
  `Signs` (what holds, not to press).
- **Group:** `SectionLabel` (with one text action), `Slab` (`choice` names a list where one is picked), `MRow`, `KV`.
  In front of a row: `Avatar`, `pic` (object), `Leaf` (date) or `icon`, one kind for all rows of a slab. At its end: a value, `Dial mini`, `Spark`, `Leaf`.
  A row that opens something ends in an arrow, a date or a small dial. A row that acts at once has none and its name is violet.
- **Press:** `MButton` primary, secondary, quiet or danger, `Foot` to keep it in reach.
- **Choose:** `MSeg` for 2 to 4, `Pills` for more, `MRow picked` for people and things, `Days`, `Times`, `Stepper`, `MSwitch`, `MCheck` for consent.
- **Type:** `MField` inside `.fields` or `.two`, `MSearch`, `OtpFields`, `.slider`.
- **Show:** `Range` (`marks` writes the ends of the target under it), `Track`, `Trend`, `Spark`, `Bars`, `Beads`, `Steps`, `Line`, `Path` (stations of an
  order or a claim), `Way` (from one side to the other), `DoseDay` (morning, midday, evening, night), `Faces`.
- **Say:** `MBanner` (a sentence, never a box), `Points`, `StateLine`, `MToast`.
- **Fold away:** `MDisclosure`, `MMenu`, `BottomSheet` (`foot` keeps its buttons in place), `ProtoBox` for demo controls.

## How an icon is made

There are two kinds, and they belong to the same sheet as the keys they sit on.

| | Object (3D picture) | Line icon |
|---|---|---|
| Is for | a thing, a place, a person | an action, or a small sign next to a word |
| Size | 26 px and up | 12 to 30 px |
| Made of | the white of the sheet, with rounded edges, matte | one ink line, 1.8 on a 24 grid, round ends, over a soft fill of 14 % |
| Seen | straight from the front, lit from the top left, its shadow falls to the bottom right | flat |
| Chosen | the part under it is pressed in | the fill gets stronger (`--body`), as in the tab bar |

- **Colour tells, it does not decorate.** White and stone are the body. Violet is the one part that says what it is: the hand
  of the clock, the cross of the hospital. Red is only for blood, the heart and an emergency. Amber is only for the sun.
  Organs share one flesh tone, people a skin tone and white or violet clothes. The colours are `PALETTE` in `art/kit.py`.
- **It works on both sheets.** Ink stays inside a lighter part. At the edge it would vanish in the dark, so wheels and handles are
  violet. Only hair is dark.
- **One idea each.** The outline alone must say what it is at 40 px. No small text, no scene, no second thing beside it.
- **The same size to the eye.** `finish()` in `art/kit.py` evens out how large an object looks, not how wide it is.
- **The same shape in both kinds.** A bell is the same bell as an object and as a line.
- **A new line icon** is one row in `ICONS` in `art/line.py`. A word that means the same goes next to it as a second name, not
  into a second drawing. `check.mjs` fails a screen that asks for an icon that is not there.
- Only the marks of Apple and Google are not ours. They keep the shape their owners gave them.

## Objects

One object, one meaning. `Avatar name` finds the face or the place by itself (`DB.faceOf`). Its bust stands where the real app shows the person's photo.

| Meaning | Object |
|---|---|
| Your records · a paper or report · file to keep · share or send | `records` · `report` · `pdf` · `share` |
| Backed up · add a paper | `upload` · `camera` |
| Tests · scans · visits and notes · hospital stay · vaccines · readings | `lab` · `xray` · `stethoscope` · `bed` · `vial` · `heartmonitor` |
| The body, conditions · medicines in general · one medicine | `mannequin`, or the organ or reading it is about · `pillbottle` · its own form (`DB.medObj`) |
| Heart rate · blood pressure · glucose · weight · steps · temperature | `heart` · `cuff` · `glucose` · `scale` · `shoe` · `thermometer` |
| Hospital or clinic · pharmacy · home · place | `hospital` · `shop` · `home` · `pin` |
| Date or visit · time, how long · times of day | `calendar` · `clock` · `sunrise` `sun` `sunset` `moon` |
| Protected, checked · closed, open · who may see it, a consent · who saw it | `shield` · `lock` `unlock` · `key` · `seen` (`eye` is the body part) |
| You · Medical ID, your details · ABHA · insurance | `user` or your face · `idcard` · `abha` · `insurance` |
| Proof of who you are | `fingerprint` (Aadhaar) · `mobile` · `licence` · `pan` |
| Bill or claim · money, refund · card · bank | `receipt` · `cash` · `card` · `bank` |
| Order · parcel · on its way · done | `bag` · `box` · `scooter` · `tick` |
| Family, contacts · children · help, the control room of an SOS, the Grievance Officer · call · letter, complaint | `people` · `teddy` · `headset` · `phone` · `letter` |
| SOS · a crew that is named · an alert, a reminder · food, meal plan · drinking water | `sos` · `ambulance` · `bell` · `calorie` · `water` |
| Video visit · advice, message | `video` · `chat` |
| Law, rules and your rights · report misuse · delete · language | `scales` · `flag` · `bin` · `translate` |
| Take a photo · picture · phone or this device · scan a code · watch | `camera` · `photo` · `mobile` · `scan` · `watch` |
| Better, same, worse · dizzy, shaky, sick | `smile` `neutral` `sad` · `dizzy` `sweat` `queasy` |

## Relief

Four numbers describe any part; one recipe in `neu.css` turns them into light and shade.

| Property | Meaning |
|---|---|
| `--up` / `--e` | raised 0 to 1 / height in px (slab 10, key 6, small 3 to 4, dial disc 12) |
| `--dent` / `--deep` | pressed in 0 to 1 / depth in px (3 to 6) |
| `--lift` | how far the whole relief is out. Inherited, so one number flattens a page |

A touch moves `--up` to 0 and `--dent` to 1: the same part goes down, it does not swap two looks.

## Motion

| Move | When |
|---|---|
| Ridge out | open a page: a ridge runs out from the finger, the old relief sinks, the new one rises behind it |
| Ridge home | go back: the same ridge returns to where it came from |
| Slab | a sheet lifts out of the bottom edge while the page goes flat |
| Roll | wells and knobs roll along their groove |

A page takes 560 ms, a sheet 620 ms to come and 320 ms to go, a press 120 ms. For 400 ms after a page opens, the
second tap of a double tap is ignored.

## Fixed points

- QR codes stay dark on a light plaque in both themes. The ABHA card and the insurance card are the only violet slabs.
- No red cross on white and no white cross on red, in art or UI (Geneva Conventions Act 1960, India). Lawyer to confirm.
- There is no WhatsApp: patients use the app or the website. `pxBook` is a page in the browser, `pxChat` is in the app.
- "Above target" compares a number with the person's own target. What it means is for a clinician. Targets
  and thresholds in the sample data need clinical review.

Drawn from: design-critique and accessibility-review (hierarchy, contrast, targets), ux-copy, happy and unhappy
path audits, interface-design (tokens, one depth strategy), high-end-visual-design (large soft shadows, few parts),
design-taste-frontend (space, no cookie-cutter cards), emil-design-eng (short, physical motion), ui-ux-pro-max
(touch and type minimums). Left out on purpose, because they fight neumorphism: glass, badges above titles, double
frames, no shadow at rest, slow 800 ms fades.
