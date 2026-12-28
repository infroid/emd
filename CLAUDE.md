# EaseMyDisease

A health app for India: one patient app, and apps for clinics and hospitals later. This repo holds the landing page, the
app prototypes and the docs. There is no backend here.

## Where things are

| Path | What |
|---|---|
| `site/` | the live landing page. **Merging a change here to `main` publishes it** |
| `mockup/neu/` | **the app prototype**: 106 screens in the soft neumorphic look, the one the owner chose on 28 Dec 2026. Build here |
| `mockup/checks.mjs`, `mockup/shots.mjs` | what the checks share, and the script that takes the landing page pictures |
| `brand/logos/` | the logo in every size and shape. `site/` and `mockup/neu/` hold copies of what they show |
| `docs/PRD.md` | the one PRD: what we build, for whom, what ships when. **Read this first** |
| `docs/architecture.md` | how it is built |
| `docs/plan/index.html` | one detail page per module, opens in a browser |
| `docs/` | also the status, the decisions, the interview kit and the briefs for the lawyer and the clinician |

## Before you change something people see

Load the skill [`emd-ui`](.claude/skills/emd-ui/SKILL.md). It has the rules for every screen, says which outside
design skill to use, and which checks to run. The rules of the material are in [`mockup/neu/DESIGN.md`](mockup/neu/DESIGN.md).

## Always

- This repo is public. No names, contacts or private details of real people.
- Do not merge, publish, send or spend without the owner's yes.
- Nothing here is medical or legal advice. Mark what a clinician or a lawyer has to check.
- Health data: say who sees it, for what, and until when.
- One place for each fact. Link to it, do not copy it. No stray files.
