# Can people read the soft look?

_Measured on 28 Dec 2026 on the code of pull request 13 (`d9e48af`): all 105 screens, 94 for patients and 11 for clinics, at the size of a cheap phone (360 x 800). No person was asked. That is the job of the [app test](../interviews/app-test.md)._

**Answer:** the words are fine indoors. The soft grey edge is not enough to show what can be pressed, and in bright light it is almost gone.

![Three screens, as they are and with clear edges. Top row in a room, bottom row outside in daylight](app-readability/edges-and-glare.webp)

_Pairs: as it is, then with clear edges. Top row: in a room. Bottom row: calculated for daylight outside, not in the sun, 10,000 lux._

## What was found

| Found | Number | Guideline |
|---|---|---|
| Parts to press with only a soft edge | 365 of 874. In 144 of them there is no word inside, only a picture | |
| Contrast of that edge in a room | **1.27** to 1 (dark look 1.17) | 3 to 1 |
| The same edge outside, at 10,000 and 30,000 lux | 1.19 and 1.11 to 1 🟡 | 3 to 1 |
| Raised or sunken discs that look like buttons and do nothing | 72 on 22 screens | |
| Parts to press smaller than 48 | 106. Most are 44 to 46, the days in booking are 43 wide | 48 (Android) |
| Small grey words, in a room | 6.7 to 1, good | 4.5 to 1 |
| Small grey words outside, at 10,000 lux | 2.8 to 1 🟡 | 4.5 to 1 |
| Titles that are cut off | 2 in English, 1 in Hindi | |

- **No rule is broken by the edge alone.** The guideline does not ask for a visible edge where a word or a clear picture names the button. The risk is another one: a person cannot tell a button from decoration, and the 72 discs that do nothing make it worse. Only people can show how bad that is.
- **The app already has clear edges, but few would see them.** They follow the phone's high-contrast setting, and Flutter passes that on only on iPhones and on Android 14 or newer.
- **Two dead ends found on the way:** the first page has no choice of language, and "Stop any time" on the consent page does nothing.

🟡 Assumed: a screen of 450 nits that throws back 5% of the light. Old phones measured 4.4% to 15.5%, so it can be worse. 10,000 lux is moderate daylight outside, 30,000 is bright but not direct sun.

## What gets fixed

Agreed with the work on the patient app and on the clinic apps, 28 Dec 2026. None of it is in the measured code.

1. Things that do nothing are flat. Only things to press have relief.
2. A switch **Clear edges** in the app, on every phone.
3. A choice of language on the first page.
4. Nothing to press is smaller than 48.
5. The cut titles and the dead ends.

**Not decided here:** whether clear edges become the usual look. The app test decides it with a rule set before the first talk.

## Not measured

Pages that open on top of a page, letters set larger than usual, real glass in real sun, and speed on a cheap phone.

## Measure again

After a change to the look, about a minute. Needs Flutter, and Python with `numpy` and `Pillow`:

```sh
docs/findings/app-readability/measure.sh <folder app/> <folder for results> [--dart-define=HI=true] [--dart-define=DARK=true]
python3 docs/findings/app-readability/measure.py glare 10000 screen.png seen-in-shade.png
```

## Sources

- Edges 3 to 1, words 4.5 to 1: [WCAG 2.2, 1.4.11](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) and [1.4.3](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)
- Touch size 48: [Android accessibility help](https://support.google.com/accessibility/android/answer/7101858)
- High contrast on Android 14 or newer only: [Flutter, `AccessibilityFeatures.highContrast`](https://api.flutter.dev/flutter/dart-ui/AccessibilityFeatures/highContrast.html)
- Light outside and reflections of phones: [DisplayMate](https://www.displaymate.com/Smartphone_Brightness_ShootOut_1.htm)
