# Can people read the soft look?

_Measured twice, at the width of a cheap phone (360), each page at its full length (up to 2,600), so that nothing is below the fold: on 28 Dec 2026 on the first app code (pull request 13, `d9e48af`), and on 30 Dec 2026 on the code of build 6 (pull requests 23 and 26 together, `c1cab64` and `a73fe58`), after the fixes and with all five apps in it. No person was asked. That is the job of the [app test](../interviews/app-test.md)._

**Answer:** the words are fine indoors. What looked like a button and was none is gone. The soft edge itself is as faint as before, but each person can now switch on clear edges.

![Three screens, as they are and with clear edges. Top row in a room, bottom row outside in daylight](app-readability/edges-and-glare.webp)

_Screens of the first measurement. Pairs: as it is, then with clear edges. Top row: in a room. Bottom row: calculated for daylight outside, not in the sun, 10,000 lux._

## What was found

| Measured | 28 Dec | 30 Dec | Guideline |
|---|---|---|---|
| Screens (patients + staff) | 105 (94 + 11) | 278 (101 + 177) | |
| Raised or sunken discs that look like buttons and do nothing | 72 | **0** | |
| Parts to press smaller than 48 | 106 | **0** in English. 2 in Hindi, 47.7 wide (`nuStops`, nurse) | 48 (Android) |
| Titles that are cut off, English and Hindi | 3 | **0** | |
| Parts to press with only a soft edge | 365 of 874 | 770 of 2,224 | |
| Of these, with no word inside, only a picture | 144 | 328 | |
| Contrast of that edge in a room | 1.27 to 1 | 1.27 to 1 | 3 to 1 |
| The same edges with "Clear edges" on | no switch | **3.5 to 1** | 3 to 1 |
| Small grey words, in a room | 6.7 to 1, good | not measured again | 4.5 to 1 |

**Outside** 🟡, contrast of the edge:

| Light | Soft edge | Clear edges |
|---|---|---|
| In a room | 1.27 | 3.5 |
| 10,000 lux | 1.19 | 2.2 |
| 30,000 lux | 1.11 | 1.5 |

- **No rule is broken by the soft edge alone.** The guideline does not ask for a visible edge where a word or a clear picture names the button. The risk is another one: a person cannot tell a button from decoration. Only people can show how bad that is.
- **Clear edges help a lot, but not everywhere.** Outside they stay under 3 to 1 too. Small grey words fall to 2.8 to 1 at 10,000 lux.
- **Dark look:** the soft edge is weaker still, 1.17 to 1.
- Hindi gives almost the same counts as English.

🟡 Assumed: a screen of 450 nits that throws back 5% of the light. Old phones measured 4.4% to 15.5%, so it can be worse. 10,000 lux is moderate daylight outside, 30,000 is bright but not direct sun.

## What was fixed

All five are built and measured, in pull requests 16 and 17, and still hold in build 6. Not merged yet.

1. Things that do nothing are flat. Only things to press have relief.
2. A switch **Clear edges** in the app, on every phone. Before, clear edges came only with the phone's high-contrast setting, on iPhones and on Android 14 or newer.
3. A choice of language on the first page.
4. Nothing to press is clearly smaller than 48.
5. No cut titles. The two dead ends that were found are gone.

**Not decided here:** whether clear edges become the usual look. The app test decides it with a rule set before the first talk.

## Not measured

Pages that open on top of a page, letters set larger than usual, real glass in real sun, and speed on a cheap phone.

## Measure again

After a change to the look, one to two minutes. The scripts fit the code from pull requests 16 and 17 on. Needs Flutter, and Python with `numpy` and `Pillow`:

```sh
docs/findings/app-readability/measure.sh <folder app/> <new folder for results> [--dart-define=HI=true] [--dart-define=DARK=true] [--dart-define=CLEAR=true] [--dart-define=ONLY=home,rx]
python3 docs/findings/app-readability/measure.py compare <results> <results with CLEAR=true>
python3 docs/findings/app-readability/measure.py glare 10000 screen.png seen-in-shade.png
```

## Sources

- Edges 3 to 1, words 4.5 to 1: [WCAG 2.2, 1.4.11](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) and [1.4.3](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)
- Touch size 48: [Android accessibility help](https://support.google.com/accessibility/android/answer/7101858)
- High contrast on Android 14 or newer only: [Flutter, `AccessibilityFeatures.highContrast`](https://api.flutter.dev/flutter/dart-ui/AccessibilityFeatures/highContrast.html)
- Light outside and reflections of phones: [DisplayMate](https://www.displaymate.com/Smartphone_Brightness_ShootOut_1.htm)
