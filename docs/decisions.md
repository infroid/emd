# Decisions

One line per decision. Status: **proposed** (waiting for approval) or **decided** (with date). Reasons live in the linked page.

| # | Decision | Status | Why, and the trade-off |
|---|---|---|---|
| 1 | 16 projects, built as 4 codebases: patient app, provider app, public web, one API | proposed, 25 Dec 2026 | One login and one record for a small team. Needs strict module borders. [Plan, section 4](plan/index.html#shape) |
| 2 | One provider app with workspaces switched on by plan and role, not one app per department | proposed, 25 Dec 2026 | A clinic grows without moving software. Heavier single app. [Plan](plan/index.html#shape) |
| 3 | First customer is the solo clinic, first paid product is the follow-up loop | proposed, 24 Dec 2026 | Small, testable, repeats often. Low price ceiling. [PRD](prd/first-slice-solo-clinic.md) |
| 4 | Clinic website is a free front door, not the first paid product | proposed, 25 Dec 2026 | Easy to copy, does not bring patients back by itself. [Clinic website](plan/clinic-site.html) |
| 5 | Prices to test start at ₹2,499 per doctor a month | proposed, 25 Dec 2026 | Covers running cost. 5 to 8 times the government app. [Prices](plan/index.html#pricing) |
| 6 | SOS is only a plain 112 button in Phase 1. Medical ID in Phase 2, alerts and the ER board in Phase 4 | proposed, 25 Dec 2026 | We do not run ambulances. [SOS](plan/sos.html) |
| 7 | Phases are gates, not dates | proposed, 25 Dec 2026 | Team size is not decided. [Roadmap](plan/index.html#roadmap) |
| 8 | Buy video, payments, speech and the image viewer. Export to Tally | proposed, 25 Dec 2026 | Less to run, some vendor cost. [Connections](plan/connections.html) |
| 9 | No AI diagnosis, no treatment advice, no organ scores | proposed, 25 Dec 2026 | Patient safety, possible medical device rules. [Clinical intelligence](plan/intelligence.html) |
| 10 | Remove HIPAA, ISO 27001, "not even we can read", user counts and reviews from the landing page | proposed, 25 Dec 2026 | They are not true today. [Fix now](plan/index.html#fix) |
| 11 | Patient data on Supabase Mumbai, files on S3 Mumbai. Neon and R2 only for test data and public files | proposed, 25 Dec 2026 | Neon has no India region and R2 cannot promise one. Costs more than the cheapest option. [Core](plan/core.html) |
| 12 | WhatsApp and SMS carry a reminder or a secure link, never health details | proposed, 25 Dec 2026 | WhatsApp's health policy is unclear for India. One more tap for the patient. Differs from the PRD, which sends the prescription. [Connections](plan/connections.html) |
| 13 | Signed clinical records are locked and never erased until a lawyer sets the rule | proposed, 25 Dec 2026 | Record standards and the privacy law pull in opposite directions. [Keep and delete](plan/compliance.html#retention) |
| 14 | ABDM in Phase 2, finished before the first hospital in Phase 3 | proposed, 25 Dec 2026 | Clinics can wait, new PM-JAY hospitals cannot. Takes months and outside audits. [ABDM](plan/compliance.html#abdm) |
| 15 | Medicine reminders go into the phone's own calendar in Phase 1, app alarms from Phase 2, no daily WhatsApp | proposed, 25 Dec 2026 | A daily WhatsApp would add about ₹2,390 a doctor a month (assumed) and wipe out the margin. We cannot see if a calendar alarm was followed. Differs from the PRD. [Prices](plan/index.html#pricing) |
