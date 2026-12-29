# How EMD is built

_28 Dec 2026. Decided on 29 Dec: the backend (section 2) and five apps from two codebases (section 3). The rest, Flutter included, waits for approval. The product itself is in [PRD.md](PRD.md). Facts with links and check dates are in [plan/sources.html](plan/sources.html#app-tech)._

**The answer in one line:** one Flutter codebase for the apps, Supabase in Mumbai for everything about a patient, Cloudflare for the code and the public pages, and as much work as possible on the phone.

- [1. The picture](#1-the-picture)
- [2. Backend: Cloudflare or Supabase](#2-backend-cloudflare-or-supabase)
- [3. App: Flutter or something else](#3-app-flutter-or-something-else)
- [4. What runs where](#4-what-runs-where)
- [5. Small AI models for small jobs](#5-small-ai-models-for-small-jobs)
- [6. Reminders and the morning brief](#6-reminders-and-the-morning-brief)
- [7. Tracking engine](#7-tracking-engine)
- [8. New research, matched on the phone](#8-new-research-matched-on-the-phone)
- [9. AI assistants (MCP)](#9-ai-assistants-mcp)
- [10. Folders, and rules for AI-driven development](#10-folders-and-rules-for-ai-driven-development)
- [11. The mocked API, and how it is swapped](#11-the-mocked-api-and-how-it-is-swapped)
- [12. What it costs](#12-what-it-costs)
- [13. Order of work](#13-order-of-work)
- [14. What changes from the earlier plan](#14-what-changes-from-the-earlier-plan)

Labels: ✅ source opened and read · 📰 second-hand · 🟡 our guess, to test · ⚖ lawyer · ⚕ clinician.

---

## 1. The picture

```mermaid
flowchart TB
  subgraph Phone["Phone: works alone, costs us nothing"]
    UI[Patient app] --> Rules[Fixed rules<br/>trends, alerts, brief]
    Rules --> DB[(Encrypted database)]
    HC[Health Connect<br/>Apple Health] --> DB
    Cam[Camera, voice<br/>small models] --> DB
  end
  Clinic[Clinic app]
  WA[QR code or link<br/>opens a light web page]
  AI[AI assistant<br/>of the patient]
  subgraph CF["Cloudflare: runs code, keeps no patient data"]
    Worker[API and MCP server]
    Pub[Website, clinic pages<br/>research feed]
  end
  subgraph IN["Supabase, Mumbai: everything about a patient"]
    PG[(Postgres<br/>a wall per clinic)]
    Files[(Files)]
    Auth[Sign-in]
  end
  UI -->|only clinic things,<br/>or what I share| Worker
  Clinic --> Worker
  WA --> Worker
  AI -->|read only, with my yes| Worker
  Worker --> PG & Files & Auth
  Pub -->|same feed for everyone| UI
```

Three rules hold it together:

1. **Tracking stays on the phone** until the person turns on backup or shares with a doctor.
2. **What EMD stores about a patient, it stores in Mumbai.** Cloudflare runs the code and keeps nothing. Google and Apple's push services see a device number and a neutral line, the email company sees an address and a sign-in code. Speech and AI services get what one task needs. An assistant gets only what the patient shares.
3. **Everything still works without a language model.** Models add comfort, never the basics.

---

## 2. Backend: Cloudflare or Supabase

**Decided on 29 Dec 2026: both, split by one rule. Supabase in Mumbai stores, Cloudflare runs.**

| | A. Cloudflare only | B. Supabase only | **C. Supabase stores, Cloudflare runs** | D. Python server in AWS Mumbai (earlier plan) |
|---|---|---|---|---|
| Patient data stays in India | **No.** Storage can be fixed to the EU or US, not India ✅ | Main copies yes, Mumbai ✅. Logs no, see the rules below | Same as B | Yes |
| MCP for AI assistants | Strongest sign-in tools ✅ | Works, sign-in server is in beta ✅ | Strongest sign-in tools ✅ | Build it ourselves |
| Walls between clinics | In our code only | In the database | In the database | In the database |
| Jobs, queues, long work | Yes | 2 seconds of computing per call ✅ | Yes | Yes |
| Cost at 1,000 patients a month 🟡 | $5 | $25 | $30 | about $75 |
| Cost at 100,000 🟡 | $21 | $164 to $180 | $172 | not worked out |
| Leaving later | Harder, its database is not Postgres ✅ | Easy, plain Postgres ✅ | Easy | Easy |
| Things to run | 1 | 1 | 2 | 3 or more |

Costs leave out tax and the 7-day rewind. The rewind puts the database back to any minute of the last 7 days. It adds $105 a month: $100, and $5 for the bigger server it needs ✅. We need it before real patients. Sums are in [section 12](#12-what-it-costs).

**Why not Cloudflare alone.** It is the cheapest and has the best MCP tools. But none of its storage (D1, R2, KV, Durable Objects) can be kept in India ✅. Hospitals will ask, and the law may one day demand it ⚖.

**Why not Supabase alone.** It would work, and saves $5 a month and one vendor. It is our fallback. Cloudflare wins the running part because of its MCP sign-in, queues, and no 2-second limit.

**MCP does not decide this.** Since July 2026 an MCP server is a normal web function ✅, so both can host one. Both also give their own MCP servers to coding agents, so that is a draw too.

**The trade-off we accept**
- Two vendors, two consoles.
- Data passes through Cloudflare's memory while a request runs, and we cannot promise that this happens only in India. This seems true for Supabase alone as well, since its own traffic appears to run through Cloudflare 🟡.
- If a hospital's contract demands "processed only in India", the same code moves to a server in Mumbai. We write it so that it can.

**Rules from the first day**
- No patient data in D1, R2, KV, Durable Objects, Queues or Vectorize. A check in the build fails if one is added. The job stays in Postgres, a queue message carries only its number.
- The database link (Hyperdrive) runs with its cache off. It keeps answers for 60 seconds by default, and old ones for 15 more ✅, so a withdrawn consent would still work for over a minute.
- No name, reading or medicine in a log line, a web address or an error text. Supabase keeps its logs in the EU ✅.
- Our own audit log lives in Mumbai. India's cyber agency asks for 180 days of logs in India. Its FAQ also accepts logs abroad if we can hand them over in time ✅ ⚖.
- Supabase Pipelines stays off, it moves rows through Germany ✅.
- Scans stay out of Supabase's download network, which can keep a copy outside India ✅. We ask Supabase how in writing. If there is no way, files are locked before they are stored.

**Language: TypeScript for the thin API, Python for the research and AI tests.** The project rule says Python first. We ask to change it for this one part: a Python Worker took about a second to wake in a December 2025 test ✅, the MCP sign-in library is TypeScript, and the same TypeScript also runs on Supabase or a plain server. Python stays where it is strongest, in `tools/`.

---

## 3. App: Flutter or something else

**Recommendation: Flutter.** One workspace, two codebases for apps (patient, staff), shared packages underneath. They make five apps: Patient, and from the staff code Owner, Reception, Doctor and Nurse.

| | **Flutter** | React Native (Expo) | Web app on the home screen (earlier plan) |
|---|---|---|---|
| The soft look on a cheap Android | Our own small painter ✅. Old Androids draw another way, so we check there too ✅ | Inner shadows need Android 10 ✅, so old phones look different | Good, slower on cheap phones 🟡 |
| Reads Health Connect and Apple Health | One kept-up package for both ✅ | Two packages | **No** |
| Reminders set on the phone | Yes, with limits ✅ ([section 6](#6-reminders-and-the-morning-brief)) | Yes | **Weak** |
| Models, scanning, speech on the phone | Ready for models ✅. Page scanner on Android only ✅. Speech needs some code of our own ✅ | Fewer ready packages 🟡 | Little |
| Reuse of today's screens (React) | None, 106 screens are redrawn | Part of the logic | Most |
| Fix a bug the same day | Yes, over the air. Free up to 5,000 fixes sent a month, then $20 for 25,000 ✅ | Yes, over the air | Yes |
| Clinic desk on Windows or Mac | Same code, in Chrome or Edge at first | Extra work | Same code |

- **What decides it:** the ask is a tracker that reads the watch, rings on time and works offline. A web app cannot do that.
- **What we pay:** the screens are redrawn in Dart. Flutter has no inner shadow of its own, so we own a small painter for the soft look ✅.
- **The open risk:** we found no published test of many soft shadows on a 3 to 4 GB phone. So the first job is to time the three heaviest screens on one. If they stutter, shadows are saved as pictures.
- **We start with these packages:** `health` (watch data), `flutter_local_notifications` (reminders), `drift` with encryption (phone database), `flutter_riverpod`, `go_router`, `flutter_edge_ai` (optional models), Shorebird (fixes over the air).
- **Not in Flutter:** the website, clinic pages, and the page behind the QR code. They will live in `site/`, and the copies in the clinic app only show the design. Those are small plain web pages, so they open in a second on any phone with nothing to install.
- **Patient and staff apart:** they need their own permissions and privacy label, and EMD has a different legal role in each ⚖. They share all parts underneath.
- **Four staff apps from one codebase** ([decision 28](decisions.md)): each has its own name and icon, and a list says which screens it may open. Moving a job to another app is one line. The cost: five store reviews for each release. In these pages "provider app" and "clinic app" mean this one codebase.

Lowest phones: Android 8 and iOS 15 ✅. Health Connect needs Android 9 or later ✅. The optional models need Android 11 and a 64-bit phone ✅.

---

## 4. What runs where

| Job | On the phone | On our server | Costs us |
|---|---|---|---|
| Readings, trends, alerts, brief, weekly look-back | ✔ all of it | nothing | ₹0 |
| Reminders | ✔ | nothing | ₹0 |
| Watch and scale data | ✔ through Health Connect and Apple Health | nothing | ₹0 |
| Read a printed report | ✔ English print. Hindi print on Android only ✅ | only a hard one, with a yes | paise per page 🟡 |
| Short voice note by the patient | ✔ Android 12 and later ✅, with some code of our own | Hindi speech service as fallback | ₹0.49 a minute ✅ |
| Doctor's dictation | recording only | ✔ speech and draft in India | about ₹1.50 a visit 🟡 |
| News for the phone: prescription, targets, clinic message, doctor's alert | asks our server when it opens or when a push arrives | ✔ sends the push. Its text is only "Something new in EMD". Urgent and not opened: it rings again, then the second contact | ₹0 🟡 |
| Pick research that fits me | ✔ | one feed, same for everybody | a few rupees a month 🟡 |
| Prescriptions, bookings, bills, consent | a copy to read offline | ✔ Mumbai | the database bill |
| Sign-in codes by email | nothing | ✔ only for people without Google, Apple or a passkey | ₹0 at this size 🟡 |
| UPI | opens the person's own UPI app | ✔ | ₹0 with the clinic's own QR code 🟡, a fee per payment with a gateway |

**Doctor's dictation stays on a server.** In a December 2025 test on Hindi clinic talk, Gemini got 18.5% of the words wrong, Sarvam 39%, and the other five models 44% to 72% ✅. So the doctor signs every line, and we test two services on our own recordings before we pick one.

---

## 5. Small AI models for small jobs

Four layers. Each one works without the next.

| Layer | What | Which phones | Model and licence |
|---|---|---|---|
| 1. Fixed rules | Units, the person's own targets, trends, due dates, urgent words | all | none ⚕ checks the rules |
| 2. Phone tools | Scan a page, read the print, short dictation | English print on all. Page scanner on Android only, in beta ✅. Dictation from Android 12 ✅ | Google ML Kit, free 🟡 |
| 3. Optional download | Explain a word, reword, fill a form | 8 GB memory or more 🟡 | Gemma 4 E2B, 2.5 GB, Apache 2.0 ✅ |
| 4. Server in India | Doctor's dictation, messy reports, translation of replies | any | Sarvam speech (where it runs: ask in writing 🟡), Claude on Amazon's India-only route ✅ |

- **The person confirms every value** that a model read, before it is saved. The scan sits beside it.
- **MedGemma 2 stays out of the first app.** Google recommends 12 GB of memory for it, its terms put the medical device duty on us, and Google says it is not for direct patient advice ✅. We test it in `tools/` on fake reports.
- **Built-in phone models** (Gemini Nano, Apple) are an extra only. No common budget phone was on Google's list, and Apple's has no Indian language ✅.
- **Models sit behind our own small interface**, because the Flutter package for them changes often ✅. Swapping a model touches one file.
- **Test two ready-made report readers before building one.** Google's open Medical Data Toolkit (Apache 2.0) turns printed Indian lab reports and prescriptions into records in the ABDM format, and the government's app uses it ✅. It needs a server and does not read handwriting. Eka Care's open model reads lab reports too, 11 GB, so on a server ✅.
- **Test before trust:** 300 lab reports from many labs, made up or with written consent. The first 100 decide if we go on. We found no published test of phone tools on Indian reports.

---

## 6. Reminders and the morning brief

Made on the phone. No server, no cost, works in flight mode.

```mermaid
flowchart LR
  A[7:00 AM<br/>phone rings the reminder] --> B["Your brief is ready"<br/>no health words]
  B --> C[Person taps, unlocks]
  C --> D[Read watch and Apple Health now]
  D --> E[Rules pick at most 5 lines]
  E --> F[Brief]
  F --> G[3 skippable questions]
```

- **Built on the tap, not overnight.** Apple Health cannot be read while the iPhone is locked ✅.
- **What it shows, and in which order:** [PRD](PRD.md#7-reminders-and-the-morning-brief), RM-01.
- **iPhone keeps 64 reminders in its queue** ✅. The app fills the next 50 each time it opens, medicines first. A repeat takes a place too, so 5 reminders a day last about 5 days. The last place always says "Open EMD to keep your reminders".
- **Android asks for exact alarms** ✅. We ask only when a person sets a medicine time. If they say no, it comes about 10 minutes late, or later on a phone that has been lying still. The app says so.
- **Some phones kill reminders** (Xiaomi and Huawei are named ✅, a community list adds Oppo, Vivo, realme and Samsung ✅). So there is a "Test on this phone" button with steps for that brand.
- **Later, a silent push also for reminders**, when a phone has gone quiet. It says nothing about health.

**What we must not claim:** that a reminder always arrives. It is a help, not the safety net for a critical medicine.

---

## 7. Tracking engine

One catalogue, one set of rules. A new measure is one line of data, not a new screen.

```dart
Measure('glucose', Topic.glucose, Named('Fasting sugar', 'खाली पेट शुगर'),
  unit: 'mg/dL',
  canBe: (10, 1000),   // only stops a typing slip, such as 1120 for 112
  scale: (60, 160),    // the ends of the drawing
  every: _day)         // old after this time plus a quarter
// The target is not here. Only the doctor or the person sets it.
```

```mermaid
flowchart LR
  S[Watch, meter, report,<br/>typed, brief answers] --> R[(Raw readings<br/>source kept)]
  R --> P[One source wins<br/>per period, never added up]
  P --> D[(Daily summary)]
  D --> J{Rules}
  J -->|a target<br/>and a fresh value| N[on target, off target]
  J -->|something missing| X[no target set, old,<br/>never measured]
  N --> T[Topic takes its worst measure]
  X --> T
```

- **Five honest states:** on target, off target, no target set, old, never measured. Only the first may look fine.
- **A colour needs somebody's target:** the doctor's target, else the person's own, else the range printed on the lab sheet. Sleep, steps and pulse may also say "less than your usual". That is not an alert.
- **No built-in medical range.** It could turn the free app into a medical device ([PRD, section 12](PRD.md#12-privacy-and-law)). Without a target the value is shown plain, with "No target set".
- **Averages need enough readings.** The minimum is part of the catalogue line.
- **Two devices count the same steps:** the first in the list wins for that hour. Health Connect's own totals do this only for activity and sleep ✅, so our list decides for the rest.
- **Raw samples are never shared.** With a yes, a clinic or an assistant gets daily summaries: per measure and day the lowest, highest and average value, how many, and the source. A lab value goes as it is, with its date.

**Backup and sharing are two different things**

| | Backup | Share with a clinic or an AI assistant |
|---|---|---|
| What leaves | Everything, locked on the phone first | Daily summaries of the chosen topics |
| Who can read it | Only the person, with their recovery code | The clinic or assistant named in the grant |
| Where | Files in Mumbai | Postgres in Mumbai |
| Off by default | Yes | Yes |
| Ends | When switched off | On its end date, or one tap |

Lost phone and lost recovery code means a lost backup. We say so before it is switched on.

---

## 8. New research, matched on the phone

One file, the same for everybody. The phone decides what fits. So we never learn who has which illness, and it costs the same for 10 people or 100,000.

```mermaid
flowchart LR
  subgraph once["Once a night, our job"]
    S[Papers<br/>safety notices<br/>outbreaks] --> F{Strong enough?}
    F -->|no| X[Dropped, reason kept]
    F -->|yes| D[Copy the source's grade<br/>draft in plain words]
  end
  D --> C[Clinician reads<br/>and signs ⚕] --> J[(One signed file<br/>on Cloudflare)]
  J --> M
  subgraph phone["On the phone"]
    M{Fits my conditions<br/>and medicines?} -->|yes| N[One note a week<br/>in the brief]
    M -->|safety notice| A[In today's brief]
  end
```

| Source | What we take | On what terms |
|---|---|---|
| PubMed | New guidelines, reviews, large trials. Title, link, our own words | Free, 3 requests a second, 10 with a free key. Never copy an abstract, its owner may be the journal ✅ |
| PvPI and CDSCO, India's drug safety bodies | Safety notices | PDFs only, no feed found. A small script finds them, a person reads them ✅ |
| WHO outbreak news | Outbreaks, by place. Phase 3 | Open data feed, no key ✅. We link, not copy |
| Retraction Watch | Withdrawn studies | Public list, updated every working day ✅. It names no price and no licence, so we ask before launch |
| Cochrane, ICMR | Link only. Some Cochrane summaries are in Hindi already ✅ | Copying or translating needs permission ✅ |
| ClinicalTrials.gov | Nothing yet. "Open trials near me" is a later idea | India's own register mentions no such feed, so link only ✅ |

- **What gets in:** [PRD](PRD.md#8-new-research), RS-02 and RS-07. No animal studies, no preprints, no press releases.
- **How sure:** the four GRADE words that guideline writers use ✅, copied from the source, never made up. They say how sure the evidence is, not how strong the advice is. On the screen: high = "Strong", moderate = "Fairly sure", low = "Early". Very low is not shown ⚕.
- **A model may draft the plain words.** It never sets the level.
- **No medicine is promoted.** No brand names, no "ask for this drug", no sponsor. A 1954 law bans adverts of medicines for diabetes, blood pressure, heart disease and cancer, and "advert" there includes any notice or document. Only a "treatise or book" on the science is exempt ✅, and a note in an app may be neither ⚖. So no note names a medicine to ask for.
- **Retracted papers** are looked up again every night. A phone checks once a day while online and removes the note. If its file is over 7 days old, it hides all study notes until it can check.
- **Each file is signed.** The phone refuses one that is not ours.
- **The matching table** (illness and medicine words → catalogue topics) is in the same file, so nothing is asked of a server.

---

## 9. AI assistants (MCP)

MCP is the standard plug between an AI assistant and an app. A patient can let their own assistant read a part of the record.

```mermaid
sequenceDiagram
  participant P as Patient
  participant A as AI assistant
  participant W as EMD MCP server
  participant D as Mumbai database
  P->>A: "Compare my last two lipid tests"
  A->>W: Sign in
  W->>P: Which topics, for how long?
  P->>W: Lab results, 7 days
  A->>W: get_measure(ldl)
  W->>D: Is this grant still on?
  D-->>W: Yes, rows for this person and topic only
  W-->>A: Values, units, dates, source
  W->>D: Write "who saw what" line
  P->>W: Stop. Next call is refused
```

| Tool | What it does | Phase |
|---|---|---|
| `list_topics`, `get_measure`, `get_trend` | Readings the person shared | 2 |
| `list_medicines`, `get_visit`, `get_lab_report` | From the clinic record | 2 |
| `get_doctor_page` | The one-page view | 2 |
| `propose_reading`, `propose_reminder` | Lands as a draft. The person taps to accept | 2 |
| Clinic side: `today_queue`, `followups`, `draft_message` | For the doctor's own assistant, under the clinic's contract ⚖ | 3 |

**Never a tool:** sign a prescription, pay, delete, change a consent, open another person's record, download everything.

- **One grant per assistant**, by topic and end date ([PRD](PRD.md#9-ai-assistants), AI-01). Checked in the database on every call, so stopping works at once.
- **The assistant's rows are limited in the database**, not only in the code. Supabase's own scopes do not limit tables ✅.
- **Phone-only data is invisible** to an assistant until the person shares that topic. The screen says so.
- **What an assistant has read, we cannot take back.** The consent screen says this in one plain line, with the name of the company behind the assistant ⚖.
- **Text inside a record is data, not orders.** Answers carry values and fields, so that a sentence hidden in a report cannot steer the assistant.

---

## 10. Folders, and rules for AI-driven development

```
infroid/emd
  app/                    Flutter workspace
    CLAUDE.md             where things go, rules, commands
    apps/patient/         store app 1. lib/features/<name>/ holds the screens of one subject
    apps/provider/        store apps 2 to 5: owner, reception, doctor, nurse
    packages/emd_ui/      the soft look: colours, relief, parts. Knows no data
    packages/emd_api/     the client, generated from contract/. Never edited by hand
    packages/emd_core/    plain Dart: measure catalogue, doses, lab results, rules
    packages/emd_data/    repositories, the pretend server, what stays on the phone
    packages/emd_frame/   what both apps share: routes, bottom bar, loading, errors
    packages/emd_test/    opens and measures every screen
    tool/check.dart       the one command that checks everything
  contract/
    parts/*.yaml          the API, written first
    fixtures/             made-up answers, checked against it
  api/                    later: TypeScript, one folder per module
  tools/                  later: Python with uv. Research feed, AI tests
  site/                   the website. Later also clinic pages and the page behind the QR code
  mockup/neu/             the picture to match, until every screen is in app/
  docs/                   PRD.md, architecture.md, plan/, decisions.md, status.md
```

What makes it easy for an AI agent, and for the next person:

1. **One feature, one folder:** its screens, words, routes and tests.
2. **Features never import each other.** They open each other by route.
3. **Route name = screen id in the mockup** (`rx`, `dxToday`). An agent compares two pictures.
4. **Screens only place parts.** No colour, shadow or text style outside `emd_ui`.
5. **One way in:** screen → controller → repository. A screen without logic may read directly. Only repositories touch the network, the database or a plugin.
6. **Files stay under about 250 lines.**
7. **One command checks everything:** `dart run tool/check.dart`. Format, analyser, words, contract and all tests.
8. **Rules are code, and tests are examples.** Each measure rule has a table of inputs and expected states that a clinician can read ⚕.
9. **The contract comes first.** An agent changes `contract/parts/`, then the client, mock and server follow.
10. **Decisions are written once**, in `docs/decisions.md`, so no agent argues them again.

**What agents get wrong, and what we do about it**

| Finding | What we do |
|---|---|
| In the Flutter team's own test, agents did well on state (96%), tests (78%) and routing (75%). They rarely got API calls (11%), web (14%) or safe storage of sign-in keys (1%) fully right ✅ | Those three are written once, in `emd_data`, and a person reviews every change there |
| In one study, instruction files made agents over 20% dearer and mostly no better. They helped only with unusual rules ✅ | `CLAUDE.md` holds only commands and unusual rules. Longer recipes are skills that load when needed |
| Dart has an official tool server that lets an agent check, test and look at the running app ✅ | Switched on in the repo. Still marked experimental |

---

## 11. The mocked API, and how it is swapped

```mermaid
flowchart LR
  S[Screen] --> C[Controller] --> R[Repository] --> G["Client made from the contract"] --> X{EMD_API}
  X -->|mock, now| M[Made-up answers<br/>slow, offline, error, empty]
  X -->|https, later| W[Cloudflare Worker]
  R --> L[(Phone database)]
```

- The mock sits at the lowest point, so everything above it is already the real code.
- Going live changes one build value and no screen.
- The server must answer the same fixtures before the first clinic uses it.
- Tracking skips the API. It goes from the repository to the phone's own database. Until the first build on a real phone it is kept in memory only.

---

## 12. What it costs

At ₹90 to the dollar 🟡. Prices read on 28 Dec 2026 ✅, usage is a guess 🟡.

| Stage | Supabase | Cloudflare | Total a month |
|---|---|---|---|
| Now: screens and mock | none | none | **₹0** |
| Backend with made-up data | Free plan | Free plan | **₹0** |
| First real patient | 25 + 15 server − 10 credit + 100 rewind = $130 | $5 | **$135, about ₹12,150** |
| 10,000 patients a month | same | $5 | **about ₹12,150** |
| 100,000 patients a month | $164 + 100 = $264 | $8 | **$272, about ₹24,500** |

- **8 paying doctors cover the hosting.** The sum is in the [PRD, section 13](PRD.md#13-money).
- **A free tracker user costs almost nothing**, because their phone does the work. That is what lets the free app grow without a bill.
- **Real costs to watch:** speech minutes, the language model, and file downloads (about $72 of the $272 in the last row).
- **Store fees:** Apple $99 a year, Google $25 once 🟡.
- Paid services start only with your yes.

**Does each outside service earn its place?** The test: no value for the money, no contract.

| Service | Cost 🟡 | Verdict |
|---|---|---|
| WhatsApp | ₹399 a doctor a month | **Dropped.** The app and the website do the same |
| SMS, also for sign-in codes | ₹0.20 each, and ₹5,900 a year to register | **Dropped.** Google, Apple, passkey or email code |
| Proof of a phone number, only when needed | ₹0: the person sends us a WhatsApp message, [not charged by Meta](plan/sources.html#wa-service-messages-paid) ✅. Needs one spare Indian number | **Optional.** [How it works](plan/core.html#phone-check) |
| App notices, calendar entries | ₹0 | **Keep** |
| Speech for dictation | ₹404 a doctor a month | **Keep.** It is what the doctor pays for. The open model is tested first |
| Language model for the draft | ₹412 a doctor a month | **Keep.** Same reason |
| Database, files, API | ₹12,150 a month, shared | **Keep.** Starts with the first real patient |
| Payment gateway | a fee per payment, paid by the clinic | **Optional.** The clinic's own UPI QR code is free |
| Video visits | per minute | **Later, at cost,** Phase 2 |
| SMS or voice calls for SOS | per alert | **Decide in Phase 4.** Until then the patient's own phone sends the text |

---

## 13. Order of work

```mermaid
flowchart LR
  U[Now<br/>all screens, mock] --> P1a[Tracker on the phone<br/>typed readings, reminders,<br/>brief, watch data]
  U --> P0[Foundation<br/>sign-in, clinics, consent,<br/>audit in Mumbai]
  P0 --> P1b[Clinic loop<br/>speak, sign, check in,<br/>worry first]
  P1a --> P1b
  P1b --> P2[Reports by photo, research,<br/>AI assistants, ABDM]
  P2 --> P3[Bluetooth devices,<br/>bedside view, hospital]
```

- **The tracker needs no account and no server.** The notice and the yes come at first open. Sign-in is asked only to link a clinic, share or back up.
- It is built beside the foundation. Until the lawyer has cleared the alert words, we test it with made-up readings only ⚖.
- **Money comes only from the clinic loop.** So the tracker gets one small first version, not all measures at once.
- **Bridge between them:** the doctor's one-page view. The tracker makes the visit better, and the visit gives the tracker its targets.

---

## 14. What changes from the earlier plan

| Earlier | Now | Why |
|---|---|---|
| React web app, native shell later | Flutter, native from the start | Watch data, reminders, offline |
| Python and FastAPI for the API | TypeScript on Cloudflare. Python for research and AI tests | Fast start, MCP sign-in, can move |
| Files on S3 Mumbai | Supabase files, Mumbai. S3 if files grow large | One thing less to run |
| Neon and R2 for test data and public files | R2 for public files only, no Neon | Fewer vendors |
| Tracking in Phase 2, wearables in Phase 3 | Small tracker and watch data in Phase 1 | Asked for, and it costs almost nothing to run |
| Medicine times go to the phone's calendar | The app rings by itself. Calendar only for people without the app | Flutter can do it |
| WhatsApp for booking, links and check-ins | The app or the website. QR code at the clinic, calendar, call list | ₹399 a doctor a month saved |
| About $175 a month at the start | $135 | No servers of our own |

Open points are in [PRD, section 16](PRD.md#16-open-questions).
