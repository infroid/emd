# EaseMyDisease

One sheet, one thing. Show it, then name it.

The whole app is one sheet of soft material, lit from the top left. A part you touch rises out of it, a place for
something is pressed in. The same parts make five apps: Patient, Doctor, Nurse, Hospital Reception and Hospital Owner.
The apps differ in what they show, never in how it looks.

## Rules for every screen

1. **One question, one hero, one filled button.** The hero is a dial, a large number, a person or one sentence.
2. **Relief is for what you touch, or for the one thing you read.** At most six raised parts before scrolling. Never a
   raised part inside a raised part. No lines between rows, no box around a row.
3. **By sight or by name.** Medicines, readings and kinds of records stand side by side (`Rings`, `Keys` with big
   `KeyItem`). People, visits and bills stand in a list (`Slab` with `Row`), each with a face, an object or a day in front.
4. **When all is well there is no colour.** Violet acts or is chosen. Amber: keep an eye on this. Red: emergency, overdue,
   or destroys something. Never colour alone: a word or a sign goes with it.
5. **Few, plain words.** At most 45 before scrolling, no sentence over 14. If a picture, a number or the title already
   says it, leave it out.
6. **Never cut:** what is not confirmed yet, call 112, who sees what until when, name, amount and time of a dose, "not checked".
7. **Space instead of boxes.** 24 at the sides, 16 inside a group, 32 between groups.
8. **The second thing is one tap deeper**, in a sheet, a menu or `More`. Every sheet has a way out.
9. **Everyone can use it.** Words 4.5:1, edges of fields 3:1, targets 48 px, a visible focus ring, and less motion when the
   phone asks for it. A soft shadow is never the only sign that something can be pressed.
10. **The ring has one meaning**: how much is done, or how a reading stands against its target. Never a score.

## Where to look

| Question | Section |
|---|---|
| Which part do I take, and when not? | Which part, and the page of each part |
| How high, how strong, how fast? | Depth, contrast and motion |
| How does it look when it is off, wrong, loading, empty? | States |
| What goes where on a page? | Page templates |
| How do I ask for something? | Forms |
| What changes with a mouse and a wide window? | On a computer |
| What can I see here that the apps do not have yet? | Not in the apps yet |

## Words

Sentence case. A verb and what it acts on for a button: "Book visit", not "Confirm". Commas join small facts. No capitals,
no labels in colour above titles. Hindi runs longer: leave a third more room. Names in the pictures are made up.

**The small grey line.** Under a title stands a fact about this case, or nothing. Many of them make a page look busy, and
nobody reads them. Before one goes in, ask what somebody would do differently because of it.

| Stands | Goes |
|---|---|
| "10:30 AM, Koramangala" under a visit | "See all your visits" under Visits: it says what the next page holds |
| "Asked by Sana" under a refund | "The sum that goes back" under Refund: it repeats the title |
| "Not in stock" under a row that is off | "The owner sees each gap": it explains how the app works |
| "Not checked", "with a doctor until 14 June" | "For example, Asha" in a field called Name: the name is enough |

It always stays where somebody needs it to act safely: all that rule 6 names, an allergy, a dangerous value, a consent, what
it costs, and what an alarm does.

## Icons and objects

- An **object** (`EMD.Obj`) stands for one thing, everywhere: a heart, a tablet, a ward. White body, violet for the part
  that says what it is. Red only for blood, heart and emergency, amber only for the sun.
- A **part of the body** is drawn after the anatomy, not after a sign for it: the right number of lobes, chambers and bones,
  the sides of a person who faces us, a slim arm and not an athlete's. It wears its own colour, softened: violet for veins, red
  for arteries, green for bile. It has to be known at 44 px without its name, so the outline says it first and depth second.
- **Good to look at first, as true to the body as that allows.** Both have to hold; where they pull apart, leave the detail out
  and keep the shape right. One clear outline, three or four parts, three or four colours, smooth skin. Nothing smaller than a
  twelfth of the picture: no pores, fibres, small vessels or grain. The truth sits in shape, proportion, number and side.
  Teeth is the measure: a white molar with its cusps and two roots, in pink gum. The jaw bone around it was true, and too much.
- A **line icon** (`EMD.Icon`) is for an action or a small sign next to a word. `on` fills it, for the open tab.
- Never add an icon from outside. No red cross: the law keeps it for the Red Cross.

## Phone and computer

A phone is a `Screen` with a `Page`, and a `TabBar` or a `Foot`. A computer, from 900 wide, is a `Wide` with a `Rail` and a
`WideMain`: the same tabs at the side, tables instead of rows, up to three `Panes`.

## Consuming this system

- Namespace `EMD`, React 18. Every part is `window.EMD.<Name>`.
- On a design canvas, copy this system's files to `project/ds/emd/` and load, in each artboard, in this order:
  `ds/emd/tokens.css`, `ds/emd/components/bundle.css`, `ds/emd/components/bundle.js`.
- A part in an artboard: `<x-import component-from-global-scope="EMD.Row" title="Metformin" obj="tablet"></x-import>`.
  Words and numbers are plain attributes. A yes is `{{ true }}`. Lists are words: `parts="done done todo"`.
- With `href="Other.dc.html"` a part goes to that artboard in Play.
- Words on the page itself are plain markup with a type class: `hero`, `page`, `title`, `head`, `text`, `small`, `code`,
  and `muted`, `act`, `warn` or `bad` for colour. Space is a `div` with `gap-s`, `gap`, `gap-slab` or `gap-group`.
- Dark is `dark="{{ true }}"` on `Screen`, or `data-theme="dark"` on any box. Clear edges are `clear="{{ true }}"` on `Screen`, or
  `data-edges="clear"`.
- To draw a part as if somebody were using it, put it in a box with `data-look="over"`, `"focus"` or `"down"`.
- Made from code: `design-system/` in the repo, by `node design-system/build.mjs`. The Flutter parts have the same names
  with `Emd` in front (`EmdRow`). Change both, or the apps and the designs part ways.

## Index

{{INDEX}}
