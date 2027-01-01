# Depth, contrast and motion

The cards in the group "The look" show all of this. The numbers are in the tokens.

## Depth

| Height | What it is | Means |
|---|---|---|
| Deep in, 6 | the hollow of a dial or a dish | look here |
| In, 4 | a field, a groove, what is chosen | something goes in here, or is in |
| In, 3 | a part that is off | not now |
| Flat | words, rows, facts | read me |
| Up, 5 | a button, a key, a pill | press me |
| High, 10 | a group of rows | these belong together |
| Over the page | a sheet, a menu, a toast | nothing else can be touched now |

- The light comes from the top left, on every part, in light and in dark.
- A raised part never lies inside a raised part. What stands in a `Slab` is flat.
- Raised is only what can be pressed. A picture, a number or a sentence is never raised to look nice.

## Contrast

Soft edges are the weak side of this look. A shadow alone reaches about 1.3 to 1, and the rule asks for 3 to 1 where an edge is
needed to know a part. So the shadow is never the only sign:

| What | Second sign |
|---|---|
| The one important button | filled with violet |
| A field, a switch, a tick | a thin line of 3 to 1 |
| Anything chosen | violet words, and a tick where several can be chosen |
| Any other key | its sign or its words, 4.5 to 1 |
| Sunlight, a cheap screen, weak eyes | "Clear edges": a line of 3 to 1 round everything that can be pressed |

These pairs are allowed, and no others. `check.mjs` works them out again from the tokens.

{{PAIRS}}

## Motion

- Something moves to answer a press, or to show where a page came from. Nothing moves by itself, except the ball that says "please wait".
- A press goes down in 120 ms and settles in 220. A page takes 560, a sheet 620 to come and 320 to go.
- It comes up 6% too far and then rests. That is the only bounce there is.
- With less motion switched on, everything fades in 140 ms.
- A page or a sheet that has just opened takes no taps for 400 ms, so that a double tap does not land on it.
