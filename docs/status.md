# Status

_Updated 29 Dec 2026_

- **Now:** one final [PRD](PRD.md), one [tech page](architecture.md), and one detail page per module in [plan/index.html](plan/index.html) (open in a browser). Waiting for approval.
- **Being built:** the UI of all five apps in Flutter with made-up answers, no backend (pull requests 13 and 16 to 18).
- **Decisions:** 11 and 17 (Supabase in Mumbai stores, Cloudflare runs), 22 (one PRD), 23 (the look), 26 (no WhatsApp), 27 (sign-in without SMS) and 28 (five apps) are decided. The rest wait for a yes: [decisions.md](decisions.md).
- **Design:** soft neumorphic, 106 screens in `mockup/neu` (pull requests 9 and 10). Pull request 11 deletes the older looks. After a design change, retake the plan's pictures with `docs/plan/img/app-shots.mjs` and read the captions again.
- **Unconfirmed:** solo clinic as the first customer, Hindi and English first, every price and target.
- **Not started:** doctor interviews ([kit](interviews/guide.md)), the app test with 5 patients and 3 doctors ([kit](interviews/app-test.md)), [lawyer](reviews/lawyer-brief.md) and [clinician](reviews/clinician-brief.md) reviews. Hospital running cost is not modelled.
- **Facts:** checked on 25 and 28 Dec 2026, each with its source, in [plan/sources.html](plan/sources.html).
- **Readability:** no fake buttons (was 72) and nothing too small to press (was 106) on the 278 screens of all five apps (pull request 19). Soft edges stay faint (1.27 to 1), a switch gives clear ones (3.5 to 1): [app-readability.md](findings/app-readability.md).
- **Next:** approve or change decision 16 (Flutter), then 5 doctor interviews, then the tracker on real phones.
