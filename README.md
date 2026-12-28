# EaseMyDisease — App Landing Page

A mobile-first marketing landing page for **EaseMyDisease** — a calm health app that
brings one-touch **emergency SOS**, a **health vault**, an
**interactive body map**, **doctors on call** and **medication tracking** into one
place. Built for the whole family.

The page and the app share one **neumorphic material**: a single soft sheet lit from the
top left, one palette (violet to act, red for emergencies) in light and dark, and one
"ridge" transition. The phones on the page show real screens of the app mockup in
`mockup/neu/`. Rules of the material: [`mockup/neu/DESIGN.md`](mockup/neu/DESIGN.md).

## What the page covers

One phone stays in view while the words go by, and it plays the taps of each chapter.

| Section | What the phone shows |
|---|---|
| **Hero** | Home: the dose to take now, one reading to watch, the next visit |
| **Hold for help** | An SOS button you can really hold for 3 seconds (demo, nothing is sent), then the request screen |
| **Body map** | A tap on the heart, its score, then the tests behind it |
| **Records** | A photographed report, checked by you, then filed as a lab result |
| **Doctors** | Find a doctor, pick a time, pay, booked |
| **Medicines** | What runs low, the refill basket, which pharmacy brings it |
| **Privacy** | Sharing a report for some days, and the log of who looked |
| **Family, three steps, pricing, questions, coming soon** | No phone, few words |

Light and dark theme, works by keyboard, readable without scripts, and motion becomes a
short fade when the system asks for less.

## Repository layout

What we build and for whom is in [`docs/PRD.md`](docs/PRD.md); read it first. How it is built is in
[`docs/architecture.md`](docs/architecture.md), and `docs/plan/index.html` opens one page per module.

```
site/            The landing page (the deliverable)
  index.html       Full single-page site
  styles.css       Palette, the relief recipe and the layout
  main.js          Theme, the phone that follows the story, groove and bead
  assets/          Logos, app screens (light and dark), 3D objects and the font
mockup/neu/      The app prototype: 106 screens, 3D objects and their Blender sources
mockup/*.mjs     What the checks share, and the script that takes the pictures of the app
brand/logos/     The logo in every size and shape
docs/            The PRD, the plan, the decisions, the interview kit and the expert briefs
.claude/skills/emd-ui/   Rules for everything people see, and the checks to run
.github/workflows/deploy-pages.yml   Publishes site/ to GitHub Pages on push to main
```

The live site lives entirely in `site/`. Its phone shows pictures taken from `mockup/neu/`.

## Tech

Zero-dependency static site: plain **HTML + CSS + vanilla JS**, with nothing loaded from
other hosts. Five icons from [Bootstrap Icons](https://icons.getbootstrap.com/) are inline;
the font, Plus Jakarta Sans, is in `site/assets/fonts/` with its licence.

## Run locally

```bash
cd site
python3 -m http.server 8080
# open http://localhost:8080
```

## Deploy

`/.github/workflows/deploy-pages.yml` publishes `site/` to **GitHub Pages** on every
push to `main`. Enable it once under **Settings → Pages → Build and deployment →
Source: "GitHub Actions"**.

## Note

This landing page is a product demonstration. The phone shows pictures of the
app mockup in `mockup/neu/` with sample data; it is not a shipping application.
EaseMyDisease does not provide medical advice — in an emergency, call your local
emergency number.
