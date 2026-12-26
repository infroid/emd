# App prototypes

| Folder | What it is | Use it for |
|---|---|---|
| `vnext/` | Newest Claude Design of the patient app (v-next), 80 screens. Images shrunk for the repo | The look and behaviour of the patient app. Gallery: `docs/plan/screens.html` |
| `project/` | Earlier version of the same app, plus 9 first-slice screens (doctor, WhatsApp, check-in) | First-slice screens until they move to the new look |
| `tools/` | Screenshot scripts | `capture-plan.js` rebuilds the images in `docs/plan/img` |

Run: `python3 -m http.server 8765` in this folder, then open `/vnext/` or `/project/EaseMyDisease%20App.html`. Both load React from a CDN.
Deep links: `?s=<screen>&p=<json params>&t=dark`, for example `/vnext/?s=abhaConsentReq`.

Names in `vnext/` are made up. The original design used real hospitals, labs, pharmacies and an insurer as sample text; they were swapped here because this repo is public.

Known untrue claims inside the prototypes: "ABDM certified", "compliant" badges, encryption wording. See `docs/plan/index.html#fix`.

---

The original handoff note from Claude Design follows.

# CODING AGENTS: READ THIS FIRST

This is a **handoff bundle** from Claude Design (claude.ai/design).

A user mocked up designs in HTML/CSS/JS using an AI design tool, then exported this bundle so a coding agent can implement the designs for real.

## What you should do — IMPORTANT

**Read `easemydisease-app-hf/project/EaseMyDisease App.html` in full.** The user had this file open when they triggered the handoff, so it's almost certainly the primary design they want built. Read it top to bottom — don't skim. Then **follow its imports**: open every file it pulls in (shared components, CSS, scripts) so you understand how the pieces fit together before you start implementing.

**If anything is ambiguous, ask the user to confirm before you start implementing.** It's much cheaper to clarify scope up front than to build the wrong thing.

## About the design files

The design medium is **HTML/CSS/JS** — these are prototypes, not production code. Your job is to **recreate them pixel-perfectly** in whatever technology makes sense for the target codebase (React, Vue, native, whatever fits). Match the visual output; don't copy the prototype's internal structure unless it happens to fit.

**Don't render these files in a browser or take screenshots unless the user asks you to.** Everything you need — dimensions, colors, layout rules — is spelled out in the source. Read the HTML and CSS directly; a screenshot won't tell you anything they don't.

## Bundle contents

- `easemydisease-app-hf/README.md` — this file
- `easemydisease-app-hf/project/` — the `EaseMyDisease App HF` project files (HTML prototypes, assets, components)
