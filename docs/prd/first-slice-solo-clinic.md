# PRD: EMD first slice — "Follow-up loop" for solo clinics

| | |
|---|---|
| Status | Draft v0.1 · 24 Dec 2026 · for Aman's review |
| Owner | Aman |
| Goal (one line) | A solo doctor in India starts in one day, signs prescriptions from a voice note, and EMD brings patients back through a safe follow-up loop on WhatsApp and the patient app. |
| Prototype | Extends the existing Claude Design mockup in [`mockup/project`](../../mockup/project/EaseMyDisease%20App.html) with 9 new screens (see [§8](#8-screens)) |
| Waiting for a yes | [Decisions 11, 12 and 15](../decisions.md) change three things here: patient data stays on Supabase and S3 in Mumbai, not Neon or R2; WhatsApp carries a secure link, never the prescription PDF; medicine reminders use the phone's calendar. No real patient data before they are settled. |
| Not legal or clinical advice | Items marked **⚖ lawyer** need counsel. Items marked **⚕ clinician** need clinician review. |

> **Label key:** ✅ verified (source linked) · 🟡 assumed (my number or call, needs a test) · ❓ open question for Aman.

---

## 1. TL;DR

- **What we build first:** one loop for one doctor. Book on WhatsApp → consult with a voice note → doctor reviews and signs the prescription → patient gets it on WhatsApp and the app → EMD checks in on day 3 → worrying replies go to the doctor → revisit gets booked.
- **Why this slice:** voice notes and reminders are already common in India (see [§3](#3-problem-and-market-evidence)). The part that looks open is the loop after the visit, with the doctor in charge of every medical decision. This is a hypothesis, not yet tested with doctors.
- **Who pays:** solo and small-clinic doctors (general medicine, family medicine, diabetes and BP clinics). 🟡 Assumption, not confirmed by Aman.
- **What we skip:** hospitals, chains, insurance, AI diagnosis, marketplace of doctors, SOS, body map. Full list in [§5](#5-scope).
- **Biggest risk found while writing this:** voice and WhatsApp cost about ₹1,300–1,900 per doctor per month to run, at today's rates. Competitors charge ₹1,400–1,700 per doctor per month. So we cannot copy their price. See [§13](#13-unit-economics-and-pricing-hypothesis).
- **Needed from Aman:** 5–10 doctors to interview, and a yes or no on "solo clinic first" ([§2](#2-assumptions-and-open-questions)).

---

## 2. Assumptions and open questions

| # | Assumption | Status |
|---|---|---|
| A1 | First customer is a **solo clinic** (1 doctor, 0–2 helpers). This was the coordinator's recommendation, not Aman's decision. | 🟡 ❓ |
| A2 | Doctors in general / family medicine and chronic care (diabetes, BP) in Indian metros and tier-2 cities. Chronic patients revisit often, so the loop pays off. | 🟡 |
| A3 | Languages at launch: **Hindi, English, Hinglish**. Marathi, Tamil, Bengali next. | 🟡 |
| A4 | Patient channel is **WhatsApp first**, patient app second. Many patients will never install the app. | 🟡 |
| A5 | Doctor uses a **phone or tablet** at the desk. A laptop layout comes later. | 🟡 |
| A6 | Consults are **in the clinic**. Video and audio tele-consults are not in the first slice. | 🟡 |
| A7 | Doctor app ships as an **installable web app (PWA)** so onboarding takes minutes, not an app-store review. | 🟡 |
| A8 | Patient app in this slice = **one clinic at a time** (patient follows their doctor). Doctor discovery marketplace is deferred. | 🟡 |

**Questions for Aman (max 2):**
1. ❓ Can you introduce 5–10 doctors for 30-minute interviews? Without this, every "doctor wants X" line here stays a guess.
2. ❓ Is "solo clinic first" right, or do you have a hospital customer waiting? A hospital changes the slice a lot.

**Other gaps found:**
- `docs/findings/module-map.md` (named in the project instructions) is **not in either repo**. I could not compare this slice with it. Please point me to it or re-create it.
- The project notes say "clinical intelligence in closed beta". I did not rely on it. ❓ What is actually live?

---

## 3. Problem and market evidence

**Problem (solo doctor, in plain words):**
- Writing prescriptions and notes takes time, often after hours.
- Patients vanish after the first visit. The doctor never learns if the medicine worked or if the patient got worse.
- Revisits are missed, so chronic patients drift and clinic income drops.
- Records sit in paper, in photos on WhatsApp, or in a basic app the patient cannot see.

**What exists today (competitors, checked before claiming a gap):**

| Player | What we saw | Status |
|---|---|---|
| **Eka Care** | Doc Plus ₹16,999/yr, Doc Pro ₹18,749/yr (1 doctor + 2 staff, excl. 18% GST). Clinic Pro ₹1,00,000/yr (5 doctors). WhatsApp messages cost 1 credit (₹1) each. | ✅ [pricing page](https://eka.care/practice-management/plan-pricing), fetched 24 Dec 2026 |
| **Eka Care** | Picked in Nov 2026 to supply voice notes for public health facilities. | ✅ via [news report](https://analyticsindiamag.com/ai-news/nha-selects-ekacare-for-ai-voice-scribe-in-public-health-facilities), quoted from earlier research, not re-opened |
| **Healthray** | Clinical Management ₹499–699 per user per month. Patient app **not included** in listed price. | ✅ [pricing page](https://healthray.com/pricing/) |
| **HealthPlix** | Claims 14,000+ doctors and 50,000+ voice consultations. | 🟡 vendor's own claim, see [story](https://www.sarvam.ai/stories/healthplix) |
| WhatsApp reminders | Described as a normal clinic workflow. | 🟡 blog, see [post](https://dev.to/rohit_soni_0a28b1d490e930/how-ai-clinic-management-actually-works-workflows-data-and-roi-for-indian-healthcare-2026-3kl1) |

**What this means:**
- Voice notes and reminders alone will **not** make us different. Treat them as table stakes.
- 🟡 **Hypothesis for the gap:** a *doctor-controlled* follow-up loop that reads patient replies (in Hindi or Hinglish), sorts the worrying ones to the top, and ends in a booked revisit, all on a record the patient can also see. I have **not** verified that competitors lack this. First interview question: "What do you do today when a patient doesn't come back?"
- Not covered in this research: Practo Ray features, DocPulse, Clinicea, Tata 1mg / Apollo clinic tools. ❓ Next step: a proper feature and price comparison.

---

## 4. Personas

| Persona | Who | Needs | Pain today |
|---|---|---|---|
| **Dr. Meera Nair** (primary) | Solo GP, 38, Pune. 25 patients a day. Types little, speaks Hinglish. | Fast Rx. Know who got worse. Fill the revisit slots. | Evenings spent on notes. No follow-up beyond "come back if needed". |
| **Clinic helper** (secondary) | One receptionist or compounder. | Add walk-ins, see the queue, take UPI. | Paper register and WhatsApp on a personal phone. |
| **Sunita Deshmukh** (patient) | 52, diabetes and BP. Uses WhatsApp daily. Hindi/Marathi first. | Clear plan, reminders, ask the doctor without a visit. | Forgets doses, loses prescriptions, unsure if dizziness is serious. |
| **Priya** (caregiver) | Mother of an 8-year-old patient. | Manage a child's records. | Papers scattered. |

*(All names are fictional sample data used in the mockups.)*

---

## 5. Scope

### In the first slice (P0 unless noted)
1. **Front desk:** WhatsApp booking, UPI payment link, today's queue, walk-ins.
2. **Voice → prescription:** record in clinic, transcript, structured draft, doctor reviews and signs.
3. **Shared record:** patient sees visit summary and prescription in the app; doctor sees the same record.
4. **Follow-up loop:** medicine reminders, day-3 check-in, reply triage, revisit nudge.
5. **Consent ledger:** patient sees who can see what, why, until when, and can withdraw. (P0, not an add-on.)
6. **Doctor onboarding in a day** (P0): sign-up, registration number check, clinic profile, first Rx.

### Next (P1, after the first paying doctors)
- Cited patient-history summary (every line links to a source record).
- Lab report reading with doctor review.
- ABHA link and ABDM sharing (see [§11](#11-compliance-map-for-this-slice)).
- Marathi and other languages. Laptop layout. Multi-staff roles.

### Later
- Hospital modules (IPD, billing, pharmacy, lab), insurance claims, chain dashboards, CRM.

### Not now, and why
- **AI diagnosis or treatment advice.** Draft device guidance for decision-support software was not final as of mid-2026 ([Chambers](https://chambers.com/practice-guides/guides/digital-healthcare-2026/india/trends-and-developments), quoted from earlier research). ⚖ lawyer: where do summaries and alerts fall?
- Doctor marketplace, SOS, body map, family vault, insurance card. These are in the prototype but do not serve a solo clinic's first sale.
- Nutrition. Belongs to MFC. Bridge later (separate patient consent per handoff, as in project notes).

### Prototype mapping

| Prototype screen | Slice 1 decision |
|---|---|
| Home, Records, Rx, Rx detail, Notifications, Share, Privacy, Appointments | **Reuse**, localise for India (see [§15](#15-prototype-changes-needed)) |
| Doctors tab (marketplace), Booking | **Change** to "My clinic" with one doctor. Booking stays, but slots come from the clinic. |
| SOS, Body map, Family, Insurance, Video call, Chat | **Defer** |
| Visit summary, Day-3 check-in, Consent ledger | **New** (patient side) |
| Today queue, Consult, Rx review, Follow-ups | **New** (provider side) |
| WhatsApp booking and follow-up chats | **New** (illustrative) |

---

## 6. The loop

```mermaid
flowchart LR
  A[Patient books on WhatsApp] --> B[Consult in clinic<br/>doctor dictates]
  B --> C[AI drafts Rx<br/>from dictation only]
  C --> D{Doctor reviews<br/>and signs}
  D -->|signed| E[Patient gets Rx<br/>WhatsApp + app]
  E --> F[Reminders<br/>+ day-3 check-in]
  F --> G{AI sorts reply}
  G -->|worrying| H[Doctor sees first<br/>calls or offers visit]
  G -->|routine| I[Batched for review]
  H --> J[Revisit booked]
  I --> J
  J --> B
```

---

## 7. User journeys

### J1 · Booking and consent (patient, WhatsApp)

```mermaid
sequenceDiagram
  participant P as Patient (WhatsApp)
  participant E as EMD
  participant D as Doctor app
  P->>E: "Doctor se milna hai"
  E->>P: Open slots (buttons)
  P->>E: Picks Tue 10:30
  E->>D: Queue entry (source: WhatsApp)
  E->>P: Booked + UPI link
  E->>P: "Share records with the clinic?" (Yes / Not now)
  P->>E: Yes
  E->>E: Consent record (purpose, scope, expiry, timestamp)
```

### J2 · Consult to signed prescription (doctor)

```mermaid
sequenceDiagram
  participant Dr as Doctor
  participant App as Doctor app
  participant STT as Speech engine (bought)
  participant AI as Structuring model
  Dr->>App: Open patient from queue (sees allergy, last visit, meds)
  Dr->>App: Tap record (patient consent noted)
  App->>STT: Audio stream
  STT-->>App: Transcript (Hindi/English mix)
  Dr->>App: Stop
  App->>AI: Transcript + patient context
  AI-->>App: Draft Rx: only what the doctor said, each line linked to its words
  Dr->>App: Edit, then Approve and sign
  App->>App: Store signed Rx, delete audio, send to patient
```

### J3 · Day-3 check-in and triage

```mermaid
flowchart TD
  S[Day 3 after Rx] --> Q[Send check-in<br/>WhatsApp or app]
  Q --> R{Patient replies?}
  R -- no --> N[One nudge after 24 h<br/>then mark 'no reply' for doctor]
  R -- yes --> T[Translate + classify]
  T --> RF{Red-flag words or<br/>'worse' selected?}
  RF -- yes --> U[Top of doctor inbox<br/>+ push to doctor<br/>+ patient told to call 112 if severe]
  RF -- no --> V[Routine bucket]
  U --> W[Doctor: call / offer visit / send advice]
  V --> X[Doctor reviews in batch]
```

### J4 · Consent and withdrawal (patient)
1. Patient opens **Who can see my record**.
2. Sees each grant: who, what, purpose, expiry, last used.
3. Taps **Withdraw**. Access checks reject the clinic's requests from that moment. The clinic keeps records it must legally keep (⚖ lawyer: define what stays and for how long).
4. Optional uses (for example "improve EMD with my anonymised data") are **off by default** with a separate switch.

---

## 8. Screens

All mockups use the existing EMD design system (tokens, components, icons). Data is fictional. Open the live prototype from `mockup/project/EaseMyDisease App.html`. Deep links for review: `?s=dxToday`, `?s=dxConsult`, `?s=dxRx`, `?s=dxInbox`, `?s=waBook`, `?s=waFollow`, `?s=pxVisit`, `?s=pxCheckin`, `?s=pxConsent` (add `&t=dark` for dark theme).

**Flow A: book → consult → signed prescription**

![Flow A](img/flow-a-book-to-rx.png)

**Flow B: follow-up loop**

![Flow B](img/flow-b-followup-loop.png)

### 8.1 Provider console (doctor app)

<table>
<tr>
<td width="230"><img src="img/s1-01-dx-today.png" width="220" alt="Today queue"></td>
<td>

**D1 · Today queue** (`dxToday`)
- **Purpose:** see the day at a glance, start a consult in one tap.
- **Shows:** seen / waiting / needs-you counts; a banner when follow-ups need the doctor; queue rows with time, patient, reason, source (WhatsApp or app), status.
- **Rules:** queue sorted by time; walk-in added in 3 fields (name, phone, reason); red banner only for items the AI marked as possible red flags.
- **Empty state:** "No patients yet. Share your booking link."
- **Replaces:** paper register, WhatsApp chats on a personal phone.

</td>
</tr>
<tr>
<td><img src="img/s1-02-dx-consult.png" width="220" alt="Consult"></td>
<td>

**D2 · Consult with voice capture** (`dxConsult`)
- **Purpose:** capture the consult without typing.
- **Shows:** patient strip with **allergies in red**, conditions, current medicines, last results; mic with timer and level; live transcript with key terms highlighted; consent note.
- **Rules:**
  - Recording starts only after the patient's consent is noted (a single tap by the doctor or helper, stored with time).
  - Default capture is **doctor's dictation**, not the whole conversation (cheaper, less sensitive). Whole-conversation mode is optional. 🟡
  - Audio is **deleted after signing** (default). Transcript stays in the record. 🟡 ⚖ lawyer: retention.
  - Works on weak networks: audio is buffered and uploaded when the link returns.
- **Errors:** mic denied → type instead; transcript low confidence → words shown dimmed.

</td>
</tr>
<tr>
<td><img src="img/s1-03-dx-rx.png" width="220" alt="Prescription review"></td>
<td>

**D3 · Prescription review** (`dxRx`)
- **Purpose:** the doctor stays in control of every medicine.
- **Shows:** diagnosis chips; medicine lines (name, dose, timing, duration); under each line the **exact words it came from**; amber flag when a dose differs from the last Rx; allergy check result; tests, advice, revisit date; **Approve & sign**.
- **Hard rules (see [§9](#9-ai-rules)):**
  - The draft lists **only drugs the doctor said** (or carried over, labelled "Continue").
  - Nothing is sent until the doctor taps **Approve & sign**.
  - A line the AI is unsure about is flagged and blocks signing until the doctor confirms or edits it.
- **Output:** PDF with doctor's name, registration number, clinic, date; sent to patient by WhatsApp and the app. The registration number on the Rx follows the Telemedicine Practice Guidelines §3.2.5 and the IMC conduct regulations ✅ ([MoHFW PDF](https://covid19dashboard.mohfw.gov.in/pdf/Telemedicine.pdf)). ⚖ lawyer: confirm the e-signature standard needed.

</td>
</tr>
<tr>
<td><img src="img/s1-04-dx-inbox.png" width="220" alt="Follow-up inbox"></td>
<td>

**D4 · Follow-ups inbox** (`dxInbox`)
- **Purpose:** answer "who got worse?" in 10 seconds.
- **Shows:** tabs *Needs you / Routine / Done*; each card has the patient's reply, an English translation, **why it was flagged**, and doctor actions (Call, Offer visit today, Send my advice).
- **Rules:**
  - AI **sorts and translates only**. It never sends medical advice.
  - Flags use simple rules first (a list of red-flag words per language, "worse" selected, new drug plus symptom), with a model as backup. ⚕ clinician: the red-flag list must be written and signed off by doctors.
  - Patients who do not reply are shown as "no reply", never as "fine".
  - Routine items are batched; refill requests can be approved in one tap.

</td>
</tr>
</table>

### 8.2 WhatsApp journeys (illustrative)

<table>
<tr>
<td width="230"><img src="img/s1-05-wa-book.png" width="220" alt="WhatsApp booking"></td>
<td>

**W1 · Booking** (`waBook`)
- Buttons, not free text, wherever possible (fewer errors, works in any language).
- Order: slots → confirmation → UPI link → consent question.
- Uses the **official WhatsApp Business Platform** through an approved provider. The patient must have opted in. Templates are pre-approved.
- Mock only: it is not WhatsApp's real UI or branding.

</td>
</tr>
<tr>
<td><img src="img/s1-06-wa-follow.png" width="220" alt="WhatsApp follow-up"></td>
<td>

**W2 · Day-3 check-in** (`waFollow`)
- Three buttons in the patient's language. A "worse" reply or free text goes to the doctor inbox.
- Auto-reply says only: "sent to your doctor", plus **112 for emergencies**. No advice and no promise of a call or a reply time. The doctor may call, offer a visit or send advice, and the patient is only contacted if that happens.
- Doctor's own message can be sent from the app (e.g. offering a slot).

</td>
</tr>
</table>

### 8.3 Patient app (new screens)

<table>
<tr>
<td width="230"><img src="img/s1-07-px-visit.png" width="220" alt="Visit summary"></td>
<td>

**P1 · Visit summary** (`pxVisit`)
- Plain-language plan: medicines by time of day with reminder switches, next steps (revisit, tests, sugar log), signed-by badge, PDF download.
- Language switch (हिं / EN). 🟡 Medicine names stay in English; instructions translate.
- Replaces the paper slip.

</td>
</tr>
<tr>
<td><img src="img/s1-08-px-checkin.png" width="220" alt="Check-in"></td>
<td>

**P2 · Day-3 check-in** (`pxCheckin`)
- Better / Same / Worse, symptom chips, optional voice or text.
- Always-visible **emergency banner (112)**. Sending does not promise a quick reply.
- Reply lands in the doctor inbox (D4).

</td>
</tr>
<tr>
<td><img src="img/s1-09-px-consent.png" width="220" alt="Consent ledger"></td>
<td>

**P3 · Who can see my record** (`pxConsent`)
- One card per grant: **who, what, purpose, valid until, last used**, with Change and Withdraw.
- Optional uses are separate switches, **off by default** (for example, improve EMD with anonymised data).
- Access log shows every view. This is the "visible consent" promise from the mission.

</td>
</tr>
</table>

### 8.4 Existing prototype screens reused (localise first)

![Existing screens reused](img/reuse-existing.png)

Left to right: Home, Records, Rx detail, Notifications, Share, Privacy. Also reused: Rx list, Appointments, Booking (see `img/e-*.png`).

---

## 9. AI rules

1. **Structure, never recommend.** The model turns the doctor's words into fields. It does not add drugs, doses, diagnoses or tests.
2. **Show the source.** Each Rx line links to the transcript words it came from. Carried-over lines say so.
3. **Doctor signs every Rx.** No auto-send. No auto-sign.
4. **Flag, don't decide.** Dose changes, allergy matches, unclear words, and missing duration are flagged and block signing until resolved.
5. **Triage sorts and translates only.** It never replies with medical advice. The only automatic medical text is the fixed emergency line (112).
6. **Missing is not fine.** No reply is shown as "no reply".
7. **Cite when summarising** (P1): every line in a history summary links to its source record. ⚕ clinician review for clinical content.
8. **Measure it.** Before launch, build a test set of ~200 real-style consults (with consent, de-identified) labelled by 2 doctors. 🟡 Targets: drug-name and dose correct ≥ 98% after doctor edits; red-flag **recall ≥ 95%** on the test set. These targets are my assumption and need doctor input.
9. **No training on patient data** without a separate, optional patient consent (project note: that would make EMD a fiduciary for that purpose). Default off.
10. **Vendors:** speech and language-model providers get a data-processing agreement; prefer vendors that do not train on our data; check cross-border transfer. ⚖ lawyer.

---

## 10. Functional requirements

Priority: **P0** = needed for the first paying doctor. **P1** = soon after.

### Onboarding and clinic setup
| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| FR-01 | Doctor signs up with mobile OTP, enters name, registration number, council, clinic name, address, fee, hours. | P0 | New doctor reaches an empty queue in ≤ 10 min. |
| FR-02 | Registration number is shown on every Rx. Verify against the council register where possible (manual check at first). | P0 | Rx PDF shows the number; unverified doctors cannot sign. |
| FR-03 | Clinic gets a booking link and QR for the door and for WhatsApp. | P0 | Link opens the WhatsApp booking chat. |
| FR-04 | First signed Rx within 24 h of sign-up is the activation event. | P0 | Event tracked. |
| FR-05 | Import existing patients from a CSV or phone contacts. | P1 | 100 rows import with errors listed. |

### Booking and front desk
| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| FR-10 | Patient books by WhatsApp buttons or app. Slots follow doctor's hours and breaks. | P0 | No double-booking; confirmation within 5 s. |
| FR-11 | UPI payment link in confirmation; payment status shown in the queue. Pay-at-clinic allowed. | P0 | Paid / unpaid visible; failed payments retry. |
| FR-12 | Doctor or helper adds walk-ins in ≤ 3 fields. | P0 | Walk-in appears in queue instantly. |
| FR-13 | Reminders before visit (utility template), with reschedule button. | P0 | Patient can reschedule without a call. |
| FR-14 | Cancellation and no-show are tracked. | P1 | Report: no-show rate. |

### Consult and prescription
| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| FR-20 | Patient strip shows allergies, conditions, current medicines, last visit and results. | P0 | Allergies always visible in red. |
| FR-21 | Voice capture with consent note, offline buffer, Hindi/English/Hinglish. | P0 | 3-minute dictation completes on a weak 4G link; no audio lost on drop. |
| FR-22 | Draft Rx from the transcript following [§9](#9-ai-rules). | P0 | Every line the AI drafts has a source quote. A carried-over line shows "Continue" and the earlier signed Rx. A line the doctor adds is logged as doctor entry. |
| FR-23 | Doctor can edit any field by tap or voice; add a drug from a searchable list (Indian brand and generic names). | P0 | Edit changes are logged. |
| FR-24 | Allergy and duplicate-drug checks on the final Rx. Show result; the doctor decides. ⚕ clinician: rules and drug data source need review. | P0 | Known allergy match shows a blocking warning. |
| FR-25 | Approve & sign produces a PDF and a structured record (FHIR-aligned). Sent via WhatsApp and the app. | P0 | Patient receives it within 30 s. |
| FR-26 | Audio is deleted after signing; transcript and edit log stay. 🟡 | P0 | Deletion job verified. |
| FR-27 | Doctor can use templates and favourites. | P1 | |

### Follow-up loop
| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| FR-30 | Doctor sets revisit date at signing. EMD nudges the patient 2 days before and books on reply. | P0 | Patient books revisit in ≤ 2 taps. |
| FR-31 | Medicine reminders from the Rx schedule, in the phone's own calendar ([decision 15](../decisions.md)). Patient can remove them. | P0 | One tap adds the times, one delete removes them all. |
| FR-32 | Day-3 check-in (doctor can change the day or turn off per patient). | P0 | |
| FR-33 | Reply handling per [§8.1 D4](#81-provider-console-doctor-app) and J3. | P0 | Red-flag replies reach the doctor's phone as a push in ≤ 1 min. |
| FR-34 | Unanswered check-ins nudge once, then show "no reply". | P0 | |
| FR-35 | Refill requests go to the doctor, never auto-approved. | P0 | |
| FR-36 | Lab test reminders and result upload by patient photo. | P1 | |

### Shared record and consent
| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| FR-40 | Patient app shows visits, Rx, tests that the clinic shared. Doctor and patient see the same data. | P0 | Edits by doctor after signing create a new version, never overwrite. |
| FR-41 | Consent ledger per [§7 J4](#j4--consent-and-withdrawal-patient). Each grant stores who, what, purpose, expiry, time, channel. | P0 | Every access check reads the current grant state, so a request after withdrawal is rejected immediately (no cache delay). Tested. |
| FR-42 | Access log visible to patient. | P0 | Every read by a clinic user is logged. |
| FR-43 | Caregiver access for children. For under-18s, a parent or guardian gives consent. ⚖ lawyer: the DPDP Rules relax parental consent for healthcare processing ([PIB summary](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf)); confirm the exact scope for a clinic app. | P0 | |
| FR-44 | Export of own record (PDF now, FHIR bundle P1). | P1 | |
| FR-45 | Erase request and grievance contact in the app. | P0 | Grievance officer named. |

### Platform
| ID | Requirement | Pri | Acceptance |
|---|---|---|---|
| FR-50 | Multi-tenant: every row carries a clinic id; database policies enforce it. | P0 | Cross-clinic read test fails by design. |
| FR-51 | Audit trail on every read and write of patient data. | P0 | Immutable log. |
| FR-52 | Breach runbook: notify the Board and affected people. The project notes say 72 hours for the Board. ⚖ lawyer: confirm timelines in the final Rules. | P0 | Drill done before pilot. |
| FR-53 | Roles: doctor, helper (queue and payments, no clinical notes), patient, caregiver. | P0 | Helper cannot open Rx content. |

---

## 11. Compliance map for this slice

Not legal advice. Dates and duties come from public sources and the project's earlier notes. **⚖ lawyer** before pilot.

| Area | What applies | Product response | Status |
|---|---|---|---|
| **DPDP Act 2023 + Rules 2025** | Rules notified Nov 2025, rollout over about 18 months; main duties expected around mid-May 2027 (project notes; secondary sources say "12–18 months"). Needs notice, consent, purpose limit, breach intimation, grievance officer. | Consent ledger, purpose on every grant, withdrawal, breach runbook, grievance contact. Build to the 2027 standard from day one. | ✅ timeline sources: [IAPP](https://iapp.org/news/a/with-rules-finalized-india-s-dpdpa-takes-force), [YourStory](https://yourstory.com/2025/11/digital-personal-data-protection-dpdp-rules-2025-rollout-over-18-months). ⚖ |
| **EMD's role** | Provider side: likely **processor** (agreement per clinic). Patient app: likely **fiduciary** (project notes). Training models on patient data would make EMD a fiduciary for that use. | DPA template for clinics; model training off by default. | 🟡 ⚖ |
| **Telemedicine Practice Guidelines 2020** | Apply to tele-consults. Rx must show registration number (§3.2.5). Rx may be sent as a signed copy or e-Rx by any messaging platform (§3.6.4.2). Patient-initiated consult = implied consent (§3.4.1); keep a record of consent (§3.4.3). Drug lists O/A/B/prohibited (§3.7.4). | Slice 1 is in-clinic, so tele rules are not triggered, but we follow the same Rx content and consent record. Add the lists before any video or audio consult. | ✅ [MoHFW PDF](https://covid19dashboard.mohfw.gov.in/pdf/Telemedicine.pdf). ⚖: confirm whether newer NMC rules replace parts. |
| **Prescription and pharmacy rules** | Schedule drugs, e-Rx validity at pharmacies. | Rx PDF shows all required fields; no pharmacy ordering in slice 1. | ⚖ not yet checked |
| **Clinical Establishments Act / state rules, NABH** | Clinic registration and record duties vary by state. NABH is for hospitals. | Out of slice 1 scope; list per state later. | ⚖ not yet checked |
| **ABDM (ABHA, HIP/HIU, consent manager)** | Needed for sharing records across the national network. | Not in slice 1. Data model uses FHIR-aligned records so ABDM is an add-on (P1). | 🟡 |
| **WhatsApp Business Platform** | Opt-in, approved templates, pricing by message type. | Patient opt-in at first contact. Use utility templates; avoid marketing messages. | ✅ rates in [§13](#13-unit-economics-and-pricing-hypothesis). Confirm health-category message policy. ⚖ |
| **Old IT Act SPDI Rules 2011** | Medical records are "sensitive personal data". | Encryption in transit and at rest; access control; audit. | per project notes, 🟡 |
| **Landing-page "HIPAA-compliant" claim** | HIPAA is a US law. It does not apply to an Indian clinic app. The claim can mislead. | **Remove or replace** with specific claims we can prove (encryption, consent, audit). The prototype also says HIPAA in places. | ✅ flagged; ⚖ |

**Retention (project notes):** NMC suggests about 3 years for indoor records; ABDM proposal 10 years. 🟡 Default in slice 1: keep signed Rx and visit records for the life of the clinic account plus an export on exit; delete audio on signing. ⚖ confirm.

---

## 12. Data, tenancy and architecture (short)

**Principles:** Python-first, frugal, portable.

```mermaid
flowchart LR
  subgraph Clients
    DA[Doctor PWA]
    PA[Patient app / PWA]
    WA[WhatsApp via provider]
  end
  DA & PA & WA --> API[FastAPI service]
  API --> DB[(Postgres: Neon or Supabase<br/>row-level security per clinic)]
  API --> OBJ[(S3 / R2: PDFs, temp audio)]
  API --> STT[Speech-to-text vendor]
  API --> LLM[Language model: structure + translate + flag]
  API --> WAP[WhatsApp Business provider]
  API --> PAY[UPI payment gateway]
```

- **Tenancy:** clinic = tenant. Every table has `clinic_id`; Postgres row-level security enforces it; roles per clinic. Chains later add `org_id` above clinic and branch controls, without a rewrite.
- **Records:** FHIR-aligned entities so export and ABDM are easy later.

| EMD entity | FHIR resource |
|---|---|
| Patient / caregiver | Patient, RelatedPerson |
| Doctor | Practitioner, PractitionerRole |
| Clinic | Organization, Location |
| Booking | Appointment, Slot |
| Visit | Encounter |
| Prescription line | MedicationRequest |
| Signed Rx PDF | DocumentReference / Composition |
| Sugar log, vitals | Observation |
| Consent grant | Consent |
| Check-in and replies | Communication |
| Reminder plan | CarePlan, Task |

- **Build choice (🟡):** doctor app as PWA; patient app as PWA plus WhatsApp first, native later. The existing prototype is React, so screens port directly.
- **Older code:** `infroid/emd-original` (Django) is the only backend code. I did not reuse it: the slice needs multi-tenant records and WhatsApp, which it does not have. It stays untouched.
- **Security baseline:** encryption in transit and at rest, per-clinic keys later, audit log, secrets in a vault, breach runbook.

---

## 13. Unit economics and pricing hypothesis

**Verified rates** ✅: Sarvam speech-to-text ₹29.40 per hour pay-as-you-go, ₹22.80 at the top tier, excl. GST ([pricing](https://docs.sarvam.ai/api-reference-docs/pricing.md)). WhatsApp in India, per delivered message: utility ₹0.145, marketing ₹1.09; from 1 Oct 2026 service messages are charged after 1,000 free a month and utility messages inside an open window are charged ([AiSensy summary of Meta's rates](https://m.aisensy.com/blog/whatsapp-pricing-update-october-2026/); vendor blog, confirm on Meta's rate card).

**Assumed volumes** 🟡: 25 consults a day × 22 days = **550 consults/month**; 5 WhatsApp messages per consult (booking, reminder, Rx, check-in, revisit nudge); structuring model ₹0.75 per consult; hosting and storage ₹100 per doctor.

| Cost per doctor per month | A: doctor dictation (1.5 min) | B: full conversation (3 min) |
|---|---|---|
| Speech (550 × minutes ÷ 60 × ₹29.40) | ₹404 | ₹808 |
| WhatsApp (550 × msgs × ₹0.145) | ₹399 (5 msgs) | ₹478 (6 msgs) |
| Language model | ₹412 (₹0.75) | ₹550 (₹1.00) |
| Hosting | ₹100 | ₹100 |
| **Total** | **≈ ₹1,316** | **≈ ₹1,937** |

**Challenge to the obvious price:** Eka Doc Plus works out to about ₹1,417 per month and Healthray Clinical about ₹499–699 per user ([§3](#3-problem-and-market-evidence)). At a competitor-level price of ₹1,499 our margin is 12% (case A) or negative (case B). So:

| Price per doctor / month (assumed) | Gross margin, case A | Case B |
|---|---|---|
| ₹1,499 | 12% | −29% |
| ₹1,999 | 34% | 3% |
| ₹2,499 | 47% | 22% |

- **Recommendation 🟡:** test **₹2,499 per doctor per month** (incl. 18% GST extra) with doctor-dictation mode as default, or ₹1,499 base plus WhatsApp at cost like Eka's credits. Choose after 5 pilot doctors tell us what the loop is worth.
- **Ways to cut cost:** shorter capture; top-tier speech rate; cheaper open model for structuring; batch the day-3 check-ins; skip WhatsApp when the app is installed.
- Price per tier (solo / small hospital / hospital / chain) is outside this slice. Per-tier pricing stays on the project plan list.

---

## 14. Success metrics and exit criteria

All targets 🟡 (assumed, to be reset after interviews).

| Metric | Target | Why |
|---|---|---|
| Time to first signed Rx | ≤ 24 h from sign-up for 80% of doctors | "Start in a day" promise |
| Rx drafted by voice | ≥ 60% of signed Rx | Voice is actually used |
| Doctor edit rate on drafted lines | falling week to week; < 20% by week 4 | Draft quality |
| Check-in reply rate | ≥ 50% | Loop works for patients |
| Red-flag recall (test set) | ≥ 95% | Safety. A miss costs more than a false alarm. |
| Red-flag push → doctor action | median < 30 min in clinic hours | Loop closes |
| Revisit booked after check-in | +10 points vs. doctor's own baseline | Shows value |
| Unsigned Rx sent to a patient | **0** | Hard guardrail |
| Paying doctors | 10 within 90 days of pilot start | "Paying customers before the full suite" |
| Weekly active doctors / signed up | ≥ 60% at week 4 | Retention |

**Exit of slice 1:** 10 paying doctors, red-flag recall target met on the test set, no safety incident, unit margin ≥ 30%.

---

## 15. Prototype changes needed

The Claude Design prototype is a consumer app with US defaults. Before it becomes the India build:

- Currency to ₹, units to kg/cm, phone to +91, address and names to Indian samples, SOS number **112**, 12/24-hour format by user choice.
- Remove **HIPAA** wording; replace with provable claims (see [§11](#11-compliance-map-for-this-slice)).
- Insurance screen: US carrier → ABHA and PM-JAY placeholders (P1).
- Doctors tab → "My clinic" (one doctor).
- Languages: add Hindi first; the language screen exists.
- Provider screens are phone-sized only; add a laptop layout later.
- Dark theme works for the new screens (inherits tokens); not yet reviewed for contrast. Run an accessibility pass (contrast, tap size, screen reader) before pilot.
- The prototype loads React, Babel and icons from CDNs. For the real build, port to the chosen stack.

**What I changed in `mockup/project`:** added `app/screens_slice1.jsx`, `app/slice1.css`; registered the screens in `app/main.jsx`; added a custom-tab-bar hook and `?s=` deep links in `app/shell.jsx`; two lines in the HTML file. No existing screen was edited. Capture script: `mockup/tools/capture.js`.

---

## 16. Rollout plan

| Step | What | Needs |
|---|---|---|
| 0 | 5–10 doctor interviews; competitor feature and price comparison; lawyer review of ⚖ items | ❓ Aman's introductions |
| 1 | Clickable prototype with Indian data in front of 5 doctors | this PRD + mockups |
| 2 | Build thin pilot: queue, voice → Rx, PDF + WhatsApp send, **plus the consent ledger (grant, view, withdraw, access log)**. No real patient data flows until these work. Before that, fixture data only. | 2 doctors, free |
| 3 | Add follow-up loop and UPI | 5 doctors, discounted price |
| 4 | Fix metrics, set price, open to 10+ doctors | exit criteria met |

Timing is not estimated here. It depends on team size, which I do not know. ❓

---

## 17. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Voice and WhatsApp cost above competitor price | thin margin | §13 pricing, shorter capture, credits |
| Competitors already offer reply triage | weak differentiation | Check in interviews; sharpen to the doctor-controlled loop |
| Wrong or missed red flag | patient harm, trust | Rules + clinician-written list, recall target, doctor always decides, 112 line, clinician sign-off |
| Hallucinated drug or dose | patient harm | Dictation-only draft, source quote per line, mandatory doctor sign |
| Hindi/Hinglish accuracy | edit effort | Test set, show low-confidence words, easy edit |
| Consent or DPDP gaps | fines up to ₹250 crore (project notes) | Consent ledger from day one, DPA, breach drill, ⚖ review |
| WhatsApp template rejection or price change | broken loop | Keep app push as fallback; watch rate card |
| Doctors resist change | low activation | 24-hour onboarding, templates, free pilot |
| Solo-clinic revenue too small | slow growth | Price test; clinic (5-doctor) plan next |

---

## 18. Open items

**For Aman**
1. Introductions to 5–10 doctors. ❓
2. Confirm solo clinic first, or a hospital customer in hand. ❓
3. Where is `docs/findings/module-map.md`? What is actually live in clinical intelligence?
4. Who is on the team (affects the rollout plan)?

**For a lawyer** ⚖: DPDP processor/fiduciary roles; consent for voice recording; audio and record retention; e-signature on Rx; whether reply triage or summaries count as decision-support software; WhatsApp health-message policy; the HIPAA claim.

**For clinicians** ⚕: red-flag lists in Hindi/English; allergy and duplicate-drug rules and data source; check-in day and wording by condition; test-set labelling.

---

## 19. Sources

- Telemedicine Practice Guidelines (MoHFW, 2020): <https://covid19dashboard.mohfw.gov.in/pdf/Telemedicine.pdf> — fetched 24 Dec 2026.
- DPDP Rules 2025: [IAPP](https://iapp.org/news/a/with-rules-finalized-india-s-dpdpa-takes-force), [YourStory](https://yourstory.com/2025/11/digital-personal-data-protection-dpdp-rules-2025-rollout-over-18-months), [PIB](https://static.pib.gov.in/WriteReadData/specificdocs/documents/2025/nov/doc20251117695301.pdf). Exact commencement dates not confirmed from the Rules text.
- Eka Care pricing: <https://eka.care/practice-management/plan-pricing>
- Healthray pricing: <https://healthray.com/pricing/>
- Sarvam pricing: <https://docs.sarvam.ai/api-reference-docs/pricing.md>
- WhatsApp rates: <https://m.aisensy.com/blog/whatsapp-pricing-update-october-2026/> (vendor summary).
- Earlier research, quoted not re-opened: HealthPlix story, EkaCare NHA news, dev.to clinic workflow post, Chambers digital-health guide (links in [§3](#3-problem-and-market-evidence) and [§5](#5-scope)).
