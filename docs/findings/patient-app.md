# The patient app after the design review

As of 29 December 2026. Screens and made-up data only, no real backend. Aman said yes to six points of the design review. Points 3 to 6
are the patient side and are done here. What a clinician, a lawyer, a Hindi reader and the owner still have to settle is in
[`app/OPEN.md`](../../app/OPEN.md), and only there.

| Review point | What the app did before | What it does now | Where |
| --- | --- | --- | --- |
| Smaller first day | Home showed an empty medicine page over sample dials | Home asks for one thing, then shows one next step at a time. The language comes first. Nothing already asked for is asked again | `features/home`, `features/start` |
| One meaning for the ring | Doses, targets, time left, stock and counts all had the same ring | Filled: how much is done. A bead on a band: a reading against its target. Every other number has no ring | `packages/emd_ui`, rule 3 |
| Scores out of 100 | Body map and weekly page showed a score per organ | The server leaves score and state out until a clinician has approved how they are worked out. The page shows what was measured | `features/records`, `features/track` |
| Bad moments | No page without internet. A lost payment could be checked, but did not say whether money was gone. An unlikely reading was saved as typed | No internet: a saved copy and how old it is. Payment: first whether money left the account. Reading: "Is this right?" once, then undo. SOS: says that it was not sent, 112 first, sends itself when back online | `shared/`, `features/emergency`, `features/visits`, `features/pharmacy` |
| Family and caregiver | Only records that others had shared, and nominees for an emergency | Ask, choose what they see and until when, accept or refuse, see the day, stop from both sides. Home for somebody who only looks after another person | `features/family` |
| Hindi | A draft with several words for the same thing | Still a draft. One word for each thing, and a sheet for a native reader | [`app/HINDI.md`](../../app/HINDI.md) |

## Rules that came out of it

- Only what can be pressed looks raised. Soft edges are hard to see for some, so "Clear edges" in the settings draws a line around them.
- A page without internet never looks up to date. Consents, payments, free times, an SOS and what others share are never answered from a copy.
- A caregiver sees only what the person ticked, until a date, and the person can open the same page. The day is worked out on the phone and only
  those parts leave it. Nothing is ticked beforehand.
- "Not marked" is not "not taken". A caregiver is told to ask first.

## Who can see what (family view)

| | |
| --- | --- |
| Consent | The person asks, the caregiver accepts. Each part is chosen by itself |
| Purpose | To look after this person. No booking, no order, no payment, no change |
| How long | 30 days, 6 months or 1 year, then it ends by itself. Either side can stop earlier |
| Seen by | The one caregiver who accepted. EMD carries the parts that were ticked |
| Record of access | The person sees when the caregiver last looked, and Privacy lists them beside the doctors. The server still has to write down every look |
| EMD's role | Likely fiduciary, as for the whole patient app. For a lawyer to confirm |

## Not checked yet

A real phone, a screen reader, a native Hindi reader, a clinician, a lawyer, and patients. The test kit for patients is in PR #15.
