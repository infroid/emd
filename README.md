# EaseMyDisease — App Landing Page

A mobile-first marketing landing page for **EaseMyDisease** — a calm health app that
brings one-touch **emergency SOS**, a **health vault**, an
**interactive body map**, **doctors on call** and **medication tracking** into one
place. Built for the whole family.

The page and the app share one **neumorphic material**: a single soft sheet lit from the
top left, one palette (violet to act, red for emergencies) in light and dark, and one
"ridge" transition. The phones on the page show real screens of the five apps
(`app/`), taken by `site-pictures/take.sh`. Rules of the material: [`mockup/neu/DESIGN.md`](mockup/neu/DESIGN.md).

## What the page covers

One phone stays in view while the words go by, and it plays the taps of each chapter.

| Section | What the phone shows |
|---|---|
| **Hero** | Home of the patient app: the body, your health, the dose to take now |
| **Body** | A tap on the heart, then the large heart with its tests |
| **Health** | What is off target first, then fasting sugar against its target |
| **Medicines** | How much is left of each, then one medicine and its day |
| **Records** | Add a report with the camera, then the lab result |
| **Doctors** | Find a doctor, look at one, pick a time |
| **Privacy** | Sharing a report for some days, and the log of who looked |
| **Emergency** | An SOS button you can really hold for 3 seconds (demo, nothing is sent), then the request screen |
| **For clinics** | Two screens each from the reception, doctor, nurse and owner apps |
| **After the visit** | The day 3 question, and what the doctor sees |
| **Family, questions, coming soon** | No phone, few words |

No prices until the owner has set them.

Light and dark theme, works by keyboard, readable without scripts, and motion becomes a
short fade when the system asks for less.

## Repository layout

```
site/            The landing page (the deliverable)
  index.html       Full single-page site
  styles.css       Palette, the relief recipe and the layout
  main.js          Theme, the phone that follows the story, groove and bead
  assets/          Logos, app screens (light and dark), 3D objects and the font
site-pictures/   Takes the pictures of the apps for the page, light and dark
design/          The exported EaseMyDisease design system (tokens, components, UI kits)
mockup/          The high-fidelity app prototype (per-feature screens + screenshots)
mockup/neu/      The neumorphic app: 106 screens, 3D objects and their Blender sources
mockup/flat/     The same screens in a second look, flat cards and glass bars. Parked
.claude/skills/emd-ui/   Rules for everything people see, and the checks to run
.github/workflows/deploy-pages.yml   Publishes site/ to GitHub Pages on push to main
```

`design/` and `mockup/` are the source-of-truth handoffs the landing page is built
from; the live site lives entirely in `site/`.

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

This landing page is a product demonstration. The phones show pictures of the
apps with sample data; they are not on sale yet.
EaseMyDisease does not provide medical advice — in an emergency, call your local
emergency number.
