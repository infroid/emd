# EaseMyDisease

A health app for India: one patient app, and apps for clinics and hospitals later. This repo holds the landing page, the
app prototypes and the docs. There is no backend here.

## Where things are

| Path | What |
|---|---|
| `site/` | the live landing page. **Merging a change here to `main` publishes it** |
| `mockup/neu/` | the app prototype: 90 screens, soft neumorphic look. The screens of every look live here |
| `mockup/flat/` | the same screens, and a landing page, in the flat and glass look |
| `mockup/project/`, `design/` | earlier looks and the first design system. Keep, do not build on them |
| `docs/` | plan, decisions, status, findings |

## Before you change something people see

Load the skill [`emd-ui`](.claude/skills/emd-ui/SKILL.md). It has the rules for every look, says which outside design
skill to use, and which checks to run. The rules of one look are in its `DESIGN.md`.

## Always

- This repo is public. No names, contacts or private details of real people.
- Do not merge, publish, send or spend without the owner's yes.
- Nothing here is medical or legal advice. Mark what a clinician or a lawyer has to check.
- Health data: say who sees it, for what, and until when.
- One place for each fact. Link to it, do not copy it. No stray files.
