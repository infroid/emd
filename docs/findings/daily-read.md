# A short read each day

As of 29 December 2026. Aman asked for a way for a patient to get "the days read material": a page we write from several papers, or links, on the
current science about what concerns that patient. For the user alone, not for the family. Built in the patient app with example pages; the server
is pretend.

## What the person gets

```mermaid
flowchart LR
  A[Home or Your health] --> B{May the Medical ID<br>pick the reads?}
  B -- Yes --> C[Phone compares its illnesses<br>with the list]
  B -- Choose myself --> D[Topics on this phone]
  B -- Not now --> E[Nothing is picked.<br>Home does not ask again]
  C --> F[The read of today:<br>Home, morning brief, Research]
  D --> F
  F --> G[One page: answer, how sure,<br>what was found, papers]
  G --> H[Ask my doctor]
  G --> I[Open the paper]
```

- **One page a day, and only when there is something new.** The first one opened stays for the day. When all are read, Home and the brief show
  nothing and Research says "All read". A page that was written again comes back as new.
- **A page:** the question, the answer in one sentence, how sure, how many studies and people and how many from India, who has to ask first, three
  or four findings with the number of their paper, what is not known, and the papers. 50 to 80 words, less than a minute.
- **Safety notices** about a medicine do not wait for this choice.

## Rules for writing a page

| Rule | Why |
| --- | --- |
| Our own words, title and link of each paper. Never a copied abstract | Copyright, and abstracts are not plain |
| The grade is copied from one source, and the page names it (`gradedIn`). No grade there: "Not graded" | We do not judge evidence ourselves |
| The answer is no surer than the grade: early "may", moderate "most likely", no grade "seems to" | "Yes" over weak evidence would mislead |
| No brand, no medicine to ask for, no sponsor. The one filled button asks a doctor | It must not become an advert or advice |
| `checkedBy` is empty on a draft, and the page says "Not checked by a doctor" | A server for real patients never sends a draft |

The first pages: yoga, a walk after meals, remission (type 2 diabetes), low-sodium salt, readings at home (high blood pressure), breathing
exercises (asthma). They stand on 13 published sources. Twelve have a DOI: title, journal and year were compared with PubMed, which lists none of
them as retracted. The thirteenth is a guideline of WHO. Four were read as an abstract only: the trials of salt in India and China, the review of
South Asians, and the review of breathing exercises. **No clinician has read any page yet.**

## Data

| Question | Answer |
| --- | --- |
| What is used | The illnesses on the Medical ID, or topics the person picked |
| For what | Only to pick what to read. It needs its own yes, nothing is ticked beforehand |
| Where | On the phone. The server sends the same list to everybody and never hears a topic or what was opened |
| How long | The choice and the days a page was opened stay on the phone until sign-out. Today they are in memory only and are gone after a restart |
| Who can see it | Nobody but the person. No carer, no doctor, no clinic |
| Trail | None on the server, because nothing arrives there. Whether the yes needs a proof is a question for the lawyer |
| Role of EMD | Fiduciary for the patient app. It is also the publisher of the pages |
| Taking it back | "Choose topics" on the page, or Privacy, "Reads from my Medical ID" |

Children get no reads: the studies are about adults.

## Can there be a new page every day?

Not with the people in the plan, so the app promises "Short reads for you" and never a new one each day.

- A new page every day for one illness is 365 pages a year. Each needs a clinician's name.
- Assumed: 15 minutes for a clinician to check a page. One hour a week is then 4 pages a week, about 200 a year for all illnesses together.
- 200 pages over 3 illnesses is a read on about one day in five for somebody with one illness. Two hours a week double that.
- Search and first drafts can be made by a language model on our side, as the plan has it. The check can not.

## What this changes in the plan

- `RS-05` said at most one note a week in the brief. Aman's wish replaces it: at most one a day, and only a new one.
- `EvidenceStrength` has three steps, not four: GRADE has low, moderate and high. Very low is not shown.
- `docs/PRD.md` section 8 and `docs/architecture.md` section 8 are on `main` and not on this branch. Change both once the app branches are merged.

## Not built

- The nightly check for retracted papers (`RS-08`), and hiding all pages on a phone that was offline for 7 days.
- Page texts in Hindi. The app around them is in Hindi, the six pages are in English.
- A notification of its own. The read comes with the morning brief, one message a day.
- More than three illnesses.
