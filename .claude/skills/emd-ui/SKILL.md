---
name: emd-ui
description: Use when designing, building, changing or reviewing anything people see in EaseMyDisease - an app screen, part, colour, text size, movement, wording, or the landing page. Holds the rules every look follows, where each look lives, which outside design skill to load, and the checks to run before saying it is done.
---

# EaseMyDisease UI

People open this app when they are ill, worried, old, in a hurry, or in bright sun. They should see the one thing that
matters, press it, and know that it worked. A look may change how that feels, never whether it works.

## 1. Build in the soft look

| Look | Rules | Code | State |
|---|---|---|---|
| Soft neumorphic | [`mockup/neu/DESIGN.md`](../../../mockup/neu/DESIGN.md) | `mockup/neu/`, `site/` | **Build here.** Chosen by the owner on 28 Dec 2026 |
| Flat and glass | [`mockup/flat/DESIGN.md`](../../../mockup/flat/DESIGN.md) | `mockup/flat/`, `mockup/flat/landing/` | Parked. Keep it, add nothing |

Never mix two: no glass and no flat white cards in the soft look. The flat look loads its screens from `mockup/neu/app/`, so it goes
on working by itself. It has to open without errors, it does not have to be polished.

What each screen has to do is listed in [`mockup/neu/FEATURES.md`](../../../mockup/neu/FEATURES.md). Simplify by moving things a
tap deeper, not by dropping them. If something does go, write it there.

## 2. Rules for every screen

**Order**
- One question a screen, one filled button. The next thing to do is quieter, the rest is a word or behind "More".
- The number people came for is the largest thing. Show its unit smaller, what it is measured against ("target 80 to 130,
  fasting"), and when it was taken.
- All digits equally wide (`tabular-nums`), so doses and readings line up and do not jump.
- Text is 14 px or larger, 16 for reading, and only the words under the tab icons are smaller. Size and weight make the
  order. Not capitals, not colour, not a line.
- Space groups things. No hairlines between rows, no box in a box.

**Every press answers**
- Give each control all its states: rest, pressed, chosen, not yet, waiting, worked, failed. The first answer comes within
  a tenth of a second.
- After an action say what happened, where the person was looking: "Omeprazole marked as taken", not "Success".
- A sheet closes in every way people try: a pull or a tap on its handle, a tap beside it, Escape, and its own button.
- A button that cannot be used says what is missing: "Pick a time first". An error says what to do next.
- Ask "are you sure" only when it cannot be undone. Otherwise do it and offer Undo.
- SOS is held for 3 seconds, and letting go cancels. Never say that help is coming before someone has answered.
- A buzz only adds to what is seen. iPhone browsers do not have it.
- Every screen that loads or lists also has: loading, empty, failed, offline, old data (`mockup/neu/app/states.jsx`).

**Everyone can use it**
- Text has a contrast of 4.5:1, and field edges and signs 3:1, in light and dark. Behind glass, measure the worst case.
- Targets are 44 px or more. Focus is visible and never hidden under a bar. A sheet gives the focus back when it closes.
- Never by colour alone: chosen has a tick or a filled icon, a warning has a word.
- Every control has a spoken name, and the visible words are part of it.
- Movement shows where you are and is over in about 600 ms for a page or a sheet, much less for a press.
  With reduced motion it becomes a short fade.
- Leave room for Hindi. No fixed widths around words.

**Words**
- Short, plain and in sentence case. "Ends in 7 days", not "Consent expiry: 7d". A button says what it does.
- No claim that is not true today: no made-up users, ratings, certificates or answer times.

**Health**
- Red is for emergency, overdue, or destroying something. Amber is for keeping an eye on it. When all is well there is no colour.
- "Above target" compares a number with the person's own target. It is not a diagnosis. Targets, doses and thresholds in the
  samples need a clinician's review: say so where you add one.
- No red cross on white, and no white cross on red.
- Before health data is shared, show who gets it, what, and until when.

## 3. Outside design skills

Ours first. Load **one** more for the task, and up to three if the work really has separate parts. Where one disagrees with this
file or a `DESIGN.md`, ours wins.

| Task | Skill | Watch out |
|---|---|---|
| New tokens, a palette, a type pair | `ui-ux-pro-max` | It searches a list, so ask it twice with different words: for "healthcare app" its data picks neumorphism, for a clinic it picks flat. Do not use `--persist`: it writes a second design guide next to ours |
| Dense app screens, consoles for clinics | `interface-design` | It wants to keep `.interface-design/system.md`. Ours is `DESIGN.md` |
| Review of finished code | `web-design-guidelines` | It loads its rules from the web each time, so they can change |
| Last look for a machine-made feel | `impeccable` | Its installer runs a script from the web and can add hooks. Read both first, and ask the owner before installing |
| A flow, errors, empty pages | `happy-path-audit`, `unhappy-paths` | |
| Movement | `emil-design-eng` | |
| Access | `design:accessibility-review` | |

Read a skill from outside before you use it, and pin the version if it is added to this repo.

## 4. Before you say it is done

```bash
node mockup/neu/check.mjs && node mockup/neu/check.mjs --dark && node mockup/neu/check.mjs --size 320x640 --focus
site-pictures/take.sh <checkout with app/>     # after a change to an app screen that the landing page shows
```

The check opens every screen and fails what breaks the countable rules: contrast on the real pixels, size and name of every target,
words cut off, how much is on a screen, and with `--focus` a walk with the Tab key. Add screen names to check only those, and
`--click` to open a sheet first. It needs Playwright. It cannot see these, so look yourself, in light and dark, at 390 and at 320 wide:

1. Cover the screen, look for one second. Did you see the right thing first?
2. Do the task with one thumb, then with the keyboard only.
3. Do it wrong: empty, offline, twice in a row, back in the middle.
4. Is every feature in `FEATURES.md` still there?

Attach before and after pictures to the pull request.
