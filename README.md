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

Every core flow is explained to an end user with a real mockup of that screen:

| Section | Flow / screens shown |
|---|---|
| **Hero** | Home dashboard, vault and doctors, changing with the ridge |
| **SOS Emergency** | A button you can really hold for 3 seconds (demo, nothing is sent) → the request screen |
| **Body Map** | Tap-an-organ anatomy view with function & fitness scores and linked records |
| **Health Vault** | 286 records, categories, and OCR scan-to-vault auto-filing |
| **Doctors on call** | Doctor profile, fees, and an in-call video consult with live translation |
| **Medications** | 7-day adherence, refill alerts, and the diet/nutrition hand-off |
| **Family · Profile · Insurance** | Medical ID card, family vaults, digital insurance card |
| **Security** | Biometric lock, time-boxed sharing, FHIR/PDF export |
| **Every screen** | A swipe gallery: device verification (OTP), lab results, booking, chat, notifications, secure sharing |
| **How it works · Comparison · Pricing · FAQ · Coming soon** | Supporting marketing flow |

Plus a light/dark theme toggle, responsive layout, scroll-reveal animations, and
accessible nav (skip link, keyboard-dismissable drawer).

## Repository layout

```
site/            The landing page (the deliverable)
  index.html       Full single-page site
  styles.css       Palette, the relief recipe and the layout
  main.js          Theme, menu, phone demos, groove and bead
  assets/          Logos, app screens (light and dark) and 3D objects
design/          The exported EaseMyDisease design system (tokens, components, UI kits)
mockup/          The high-fidelity app prototype (per-feature screens + screenshots)
mockup/neu/      The neumorphic app: 89 screens, 3D objects and their Blender sources
.github/workflows/deploy-pages.yml   Publishes site/ to GitHub Pages on push to main
```

`design/` and `mockup/` are the source-of-truth handoffs the landing page is built
from; the live site lives entirely in `site/`.

## Tech

Zero-dependency static site — plain **HTML + CSS + vanilla JS**.
Icons via [Bootstrap Icons](https://icons.getbootstrap.com/) (CDN); fonts via Google
Fonts (Plus Jakarta Sans, Inter). With the network blocked, the layout still
renders and falls back to system fonts.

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

This landing page is a product demonstration. The phone mockups recreate the
EaseMyDisease design system in HTML/CSS; they are not the shipping application.
EaseMyDisease does not provide medical advice — in an emergency, call your local
emergency number.
