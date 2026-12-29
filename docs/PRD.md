# EaseMyDisease: product requirements

_29 Dec 2026. This is the one PRD. It replaces the first-slice PRD of 24 Dec. Waiting for approval._

**Goal in one line:** a patient tracks their whole health for free on their own phone and shares one page with their doctor. The doctor pays for the tool that brings the patient back at the right time.

Labels: ✅ source opened and read · 📰 second-hand · 🟡 our guess, to test · ⚖ needs a lawyer · ⚕ needs a clinician.
Facts with links: [plan/sources.html](plan/sources.html). How it is built: [architecture.md](architecture.md). Detail per module: [plan/index.html](plan/index.html).
All people, clinics, readings and studies in the pictures are made up.

**Words.** Health Connect, Apple Health: the phone's own store of health data. ABDM: India's health data network. ABHA: a person's account on it. FHIR: the common format for health records. PHQ-9, GAD-7: standard questions on low mood and worry. CERT-In: India's cyber agency. The Board: the data protection board. Fiduciary: answers to the person for the data. Processor: works for the clinic. Recall: inviting back a patient who is due. MCP: the standard plug between an AI assistant and an app.

| | | |
|---|---|---|
| [1. In one minute](#1-in-one-minute) | [7. Reminders and brief](#7-reminders-and-the-morning-brief) | [13. Money](#13-money) |
| [2. People](#2-people) | [8. New research](#8-new-research) | [14. How we know it works](#14-how-we-know-it-works) |
| [3. Two loops, one bridge](#3-two-loops-one-bridge) | [9. AI assistants](#9-ai-assistants) | [15. Risks](#15-risks) |
| [4. What ships when](#4-what-ships-when) | [10. Clinic loop](#10-the-clinic-loop) | [16. Open questions](#16-open-questions) |
| [5. The look](#5-the-look) | [11. Safety and AI rules](#11-safety-and-ai-rules) | [17. For the experts](#17-for-the-experts) |
| [6. Tracking everything](#6-tracking-everything) | [12. Privacy and law](#12-privacy-and-law) | |

---

## 1. In one minute

- **For the patient, free:** one app that collects every health measure, shows what is off the target today, rings on time, and shows new research that fits them. It works offline and keeps the data on the phone.
- **For the doctor, paid:** speak, check, sign. EMD checks in on day 3, puts worrying replies on top, and the patient comes back.
- **The bridge:** two things cross. To the doctor, with a yes: one page with what changed since the last visit. To the patient: the doctor's targets and medicines. Everything else works with one app alone.
- **First customer:** a solo doctor who treats diabetes and blood pressure 🟡.
- **Why this can win:** the government gives away records and booking ✅, and trackers are common. Eka Care has both halves, a clinic app and a tracker ✅. We found nobody who joins them in a loop that ends in a visit 🟡. Ask five doctors before the backend is built.
- **Now:** we are building all screens in the real app with a made-up server. No real patient data.

**What it is not:** a doctor finder, a diagnosis tool, an ambulance service, or a diet app (that is MyFoodCraving).

---

## 2. People

| Person | Wants | Lives in |
|---|---|---|
| **Aarav**, 35, diabetes and asthma, has a watch | One place for everything, and to know what matters today | Patient app |
| **Sunita Deshmukh**, 52, diabetes and BP, chats on the phone all day | To know if dizziness is serious, without a trip | The web page behind the QR code, later the app |
| **Priya**, looks after a child and a parent | One place for the family's papers and medicines | Patient app, family |
| **Dr. Meera Nair**, solo doctor, 25 patients a day | To finish the prescription fast, and to know who got worse | Doctor app |
| **Ramesh**, clinic helper | One list for bookings and walk-ins | Reception app |
| **A nurse**, in a clinic, a ward or at a patient's home | The next task, and who needs help first | Nurse app |
| **The owner** of a clinic, a hospital or several branches | Today's numbers and what waits for a yes | Owner app |

**Five apps, one look:** Owner, Reception, Doctor, Nurse and Patient ([decision 28](decisions.md)). At the first start a doctor or nurse picks where they work (own practice, small clinic, hospital, at home) and sees only what belongs there.
- **A solo doctor needs one app.** The owner's pages and the queue are inside the Doctor app.
- **Smaller jobs live inside the five:** billing and pharmacy in Reception, lab reports in Doctor, lab work in Nurse, store and hospital manager in Owner.
- **What ships first does not change:** Phase 1 still sells the follow-up loop to a solo doctor. All screens are drawn now, and later ones stay behind a switch.
- Which place shows which screens: `docs/personas.md`, which comes with [PR 18](https://github.com/infroid/emd/pull/18).

---

## 3. Two loops, one bridge

```mermaid
flowchart LR
  subgraph Free["Daily loop · on the phone · free"]
    A[Morning brief] --> B[Take, measure, answer]
    B --> C[Trends and alerts]
    C --> A
  end
  subgraph Paid["Clinic loop · the doctor pays"]
    D[Book] --> E[Speak, check, sign]
    E --> F[Day 3 check-in]
    F --> G[Worry first]
    G --> D
  end
  C -->|"one page, if I say yes"| E
  E -->|"targets and medicines"| A
```

- Each loop is useful alone. A patient without an EMD doctor still tracks. A patient without the app scans one QR code at the clinic and answers the check-in on a web page.
- Together they are hard to copy: the doctor sets the target, the phone watches it.

---

## 4. What ships when

Phases are gates, not dates. Phase 0 is the foundation, tested with made-up data only: sign-in, clinics, consent, log. The gates are in the [roadmap](plan/index.html#roadmap).

| | Phase 1 · solo clinic | Phase 2 · clinic | Phase 3 and later |
|---|---|---|---|
| **Tracking** | About 30 measures, typed or from Health Connect and Apple Health. To-do list, doctor page | All 200 or so, reports by photo, weekly look-back, questionnaires a doctor asks for ⚕ | Bluetooth meters, bedside view, optional AI model on the phone |
| **Reminders** | Morning brief, medicines, readings, quiet hours | Weekly look-back, late check-ups | Silent push as a backup |
| **Research** | none | Notes on diabetes and blood pressure first 🟡, safety notices | More conditions, outbreaks near me |
| **AI assistants** | none | Read-only, topic by topic | For the doctor's assistant ⚖ |
| **Clinic** | Queue, voice to prescription, check-ins, UPI, one web page | GST bill, pharmacy counter, lab orders, recall, ABDM | Wards, claims, chains |
| **Patient app** | Prescriptions, visits, consent, 112 | Full vault, family, video, medical ID | Claims, admission view |

**Being built now:** all screens with made-up answers, so the whole product can be seen and tested. A screen that ships later stays behind a switch. **Done when:**
- every screen opens, and shows loading, empty, offline and failed
- light, dark, English, Hindi, a 320 px phone and a screen reader pass the check
- the brief and the reminders really ring on one Android phone and one iPhone
- a build with made-up answers cannot reach a store

**A smaller way, if time is short 🟡:** ship the tracker's Phase 1 with 10 measures (sugar, BP, weight, sleep, steps, heart rate, doses, HbA1c, mood, symptoms). That is enough for a diabetes and BP doctor.

---

## 5. The look

Soft neumorphic, chosen on 28 Dec 2026. One sheet of near-white material, lit from the top left. Rules: [`mockup/neu/DESIGN.md`](https://github.com/infroid/emd/blob/38ce47e86c7db285c0c87a3cb047bdea5ef4b1de/mockup/neu/DESIGN.md), which comes with [PR 10](https://github.com/infroid/emd/pull/10).

- One question a screen, one hero, one filled button.
- Pictures before words: a ring, a chart or an object says it first.
- When all is well there is no colour. Amber means look at this. Red means emergency, late or delete.
- The emergency button sits in the middle of the bottom bar. In Phase 1 one tap opens the dialler with 112. Contacts and alerts come in Phase 4.
- In tracking, off target is amber, old and never measured are grey, nothing is red.
- Light and dark, English and Hindi, small phones, screen readers, less motion.
- **Light and cheap 🟡:** runs on Android 8, iOS 15 and 3 GB of memory. Opens in under 3 seconds on an ₹8,000 phone. Download under 40 MB. A person who only tracks calls our server once a day at most, for the research file, under 200 KB.

<table><tr>
<td><img src="plan/img/app/home.webp" width="190" alt="Home: a ring of today's doses, with the next one in the middle"><br><b>Home</b><br>Next dose, one tap</td>
<td><img src="plan/img/app/brief.webp" width="190" alt="Morning brief: sleep ring and what to do before noon"><br><b>Morning brief</b><br>Last night, then what to do</td>
<td><img src="plan/img/app/track.webp" width="190" alt="Your health: a ring of topics, four of them amber"><br><b>Your health</b><br>Every topic, 4 need a look</td>
<td><img src="plan/img/app/doctorView.webp" width="190" alt="One page for the doctor: three numbers, a trend and what to talk about"><br><b>For your doctor</b><br>One page, one minute</td>
</tr></table>

Every screen by phase: [plan/screens.html](plan/screens.html).

---

## 6. Tracking everything

<table><tr>
<td><img src="plan/img/app/trackTopic.webp" width="190" alt="Heart topic: blood pressure on top, other measures, and when each was last taken"><br><b>One topic</b><br>With the date of each reading</td>
<td><img src="plan/img/app/measure.webp" width="190" alt="Sleep: last night as a ring, 14 nights as bars"><br><b>One measure</b><br>Its shape picks the chart</td>
<td><img src="plan/img/app/trackPlan.webp" width="190" alt="What to track, grouped by who asked for it"><br><b>What to track</b><br>Doctor's list, then yours</td>
<td><img src="plan/img/app/sources.webp" width="190" alt="Where data comes from: watch, phone, meter, scale, reports"><br><b>Sources</b><br>One wins, never added up</td>
</tr></table>

### 6.1 What we track

About 200 measures in 14 topics. Each is one entry in a catalogue: name in both languages, plain meaning, unit, the numbers that catch a typing slip, how often, how many readings an average needs, where it comes from. No medical range (TR-17). A clinician signs each entry before release ⚕. The one list is in the code: `app/packages/emd_core/lib/src/measures/catalogue.dart`.

| Topic | Phase 1 | Added in Phase 2 | How often |
|---|---|---|---|
| Glucose | Fasting, after food, HbA1c | Sensor report, time in range | Daily, HbA1c every 90 days |
| Heart | BP, heart rate at rest | Heart rate variability, ECG, oxygen trend | Daily to weekly |
| Sleep | Hours, how it felt | Stages, regularity | Daily |
| Movement | Steps, exercise minutes | Fitness age, simple home tests | Daily, tests every 90 days |
| Body | Weight, waist, temperature | Body fat, muscle | Weekly to monthly |
| Food and water | Water | Meals by photo, protein, salt | Daily |
| Mind | Mood, energy, stress | PHQ-9, GAD-7, when a doctor asks | Daily, questionnaires as the doctor sets |
| Breathing | Oxygen, inhaler use | Peak flow, lung function | Daily when ill |
| Medicines | Doses taken, stock | Side effects | Every dose |
| Symptoms | What, how bad, when | Photo of a wound or rash | When it happens |
| Lab tests | LDL, HDL, triglycerides, creatinine, haemoglobin, TSH, vitamin D, B12 | Every value in a report | About yearly |
| Check-ups | Eye, foot, teeth, flu vaccine | All by age and condition ⚕ | By rule |
| Cycle | none | Cycle, pregnancy, menopause | Off until switched on |
| Records | Prescriptions, visits | Reports, scans, vaccines | When it happens |

### 6.2 Rules

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| TR-01 | Every measure shows one of five states: on target, off target, no target set, old, never measured | 1 | Only "on target" may look fine |
| TR-02 | A topic takes the state of its worst measure. Worst first: off target, old, never measured (only if somebody asked for it), no target set, on target. **An alert is a value off target.** It is open until a newer value is on target | 1 | No topic looks fine with an open alert inside. Tested for every topic |
| TR-03 | A colour needs a target: from the doctor, else the person, else the range printed on the lab sheet | 1 | The screen names whose target it is. Without one it says "No target set" |
| TR-17 | **No built-in medical range, no illness named, no meaning given.** It says "above the target Dr. Nair set", never "high blood pressure" ⚖ | 1 | A word check on every text EMD writes for tracking, brief, alerts, reminders and the store page. Not checked: a doctor's own words, names on a lab sheet, research notes on their own screen |
| TR-18 | The tracker is for adults, 18 and over, until a lawyer clears more ⚖ | 1 | First open asks the date of birth. Under 18: no tracking, brief or nudges, and the app says why |
| TR-19 | **Share the doctor page.** The person ticks the topics and an end date, 30 days suggested. Only daily summaries leave the phone. No EMD doctor: show the screen or send the PDF | 1 | Nothing leaves before the yes. After "Stop" the clinic's next request is refused |
| TR-20 | Add, change and stop a medicine by hand. List my conditions, used only on this phone | 1 | Works offline, reminders follow at once. A doctor's prescription never overwrites a line typed by hand, both are shown |
| TR-21 | App lock, encrypted database, delete one reading or everything. First open says "Your readings are only on this phone. If you lose it, they are gone" | 1 | The database file cannot be read outside the app, and the phone maker's cloud backup does not hold it |
| TR-22 | 112 in one tap from every main screen | 1 | The dialler opens with 112, in flight mode too. No screen says that help is coming |
| TR-23 | Say a reading or a symptom instead of typing | 2 | The person confirms the text. Where the phone cannot do it, the voice goes to a speech service only after a yes |
| TR-24 | Optional AI model on the phone: explains a word, fills a form. Never advice | 3 | Loaded only by a tap, on Wi-Fi, size shown, can be deleted. Every screen works without it |
| TR-25 | Sleep, steps and pulse may say "more" or "less than your usual": the average of the last 28 days, once there are 14 🟡 ⚕ | 1 | Never an alert |
| TR-04 | Each measure has its own rhythm. A value is old after that time plus a quarter | 1 | A 16-month-old value of a yearly test is grey and shows its age |
| TR-05 | Averages need a minimum number of readings | 1 | With too few it says "3 more readings needed" |
| TR-06 | Two devices count the same steps, exercise (per hour) or sleep (per night): the first in the person's list of sources wins. Never added up. Single readings such as sugar, BP and weight are all kept | 1 | Watch and phone together show the watch's steps. Two BP readings ten minutes apart are both there |
| TR-07 | Read Health Connect and Apple Health. Ask only for the types that are switched on | 1 | Works with only 30 days of history, and with any type refused |
| TR-08 | From Home, 2 taps open the number field of any measure the person tracks. A likely slip is asked about before it is saved | 1 | 1120 for sugar is asked about, 112 is not. Saved in flight mode |
| TR-09 | Every alert adds one step to the to-do list. On the measure's screen the step stands above the chart. Its words come from the doctor, or from a list a clinician signed ⚕ | 1 | An alert without a step fails the check. No step text exists outside that list |
| TR-10 | Doctor page: three numbers, one trend, what to talk about. One screen, one PDF page | 1 | A doctor reads it in under a minute 🟡 |
| TR-11 | Photo or PDF of a report is read on the phone. The person confirms each value beside the scan | 2 | No unconfirmed value ever shows as fact |
| TR-12 | Weekly look-back: what got better, what slipped, one change, and a "busy week" choice | 2 | Under 2 minutes |
| TR-13 | PHQ-9 and GAD-7 when a doctor asks, one question at a time, with a safe path for a worrying answer | 2 | See 6.3 |
| TR-14 | Bedside view for a tablet: large numbers, no scrolling, no alarms | 3 | Readable from 3 metres |
| TR-15 | Take everything out: PDF, spreadsheet and FHIR | 2 | One file, no request needed |
| TR-16 | Backup is off until switched on. It is locked on the phone before it leaves | 2 | Server staff cannot open it. Outside test before we say so |

**Never:** a health score, an organ score, "you are fine", or advice that no doctor or approved rule wrote.

### 6.3 Standard questionnaires

Two kinds, kept apart. A free tracker that screens for an illness would likely be a medical device, so the medical ones belong to the doctor ⚖.

| Questions | Where | Licence |
|---|---|---|
| **Our own:** sleep, mood, energy, stress. Three faces, one tap | Tracker, Phase 1 | Ours |
| **PHQ-9** (low mood) and **GAD-7** (worry) | Clinic loop, Phase 2. Only when the doctor asks for it, and the answers go to that doctor | Free, no permission needed 📰 |
| WHO-5 (well-being) | Not used | Not for commercial apps, unless WHO agrees ✅ |
| PSQI (sleep) | Not used | $1,000 to $20,000 a year ✅ |

**If someone answers that they think of harming themselves** ⚕

```mermaid
flowchart LR
  A[Answer above zero] --> B["Calm screen at once:<br/>Tele-MANAS 14416, one tap<br/>112 if in danger now"]
  A --> C[Top of the doctor's list,<br/>alert in 1 minute]
  C --> D{Seen?}
  D -->|"no: rings again at 2 min,<br/>then at 5 min 🟡 ⚕"| E[Clinic's second contact]
  D -->|yes| F[Doctor calls]
```

- Tele-MANAS is the government's free helpline, day and night, in 20 Indian languages ✅.
- **It is a sign, not a diagnosis.** In a US study of 1,416 mental health patients this question flagged 24%, a clinician's own check only 1.4% ✅. So the screen is calm, and a person follows up.
- **EMD shows the answers and the sum, never a label.** The doctor says what it means.
- **No doctor who agreed to answer, no questionnaire.** The person is told who reads it, and how soon.

### 6.4 Where data comes from

| Source | How | Phase |
|---|---|---|
| Android phones, and watches that share with Health Connect (Garmin does 📰, others to be checked) | Health Connect ✅ | 1 |
| Apple Watch, iPhone, its medicine list | Apple Health ✅ | 1 |
| Typed, or answered in the brief | In the app | 1 |
| Prescriptions and visits at an EMD clinic | From the clinic loop | 1 |
| Paper or PDF reports | Camera or file, read on the phone | 2 |
| Fitbit watches | Google Health API. Needs Google's review ✅ | 2 |
| Other hospitals | ABDM, with the person's yes | 2 |
| Sugar meter, BP cuff, scale | Bluetooth, for models we have tested | 3 |

- **Indian watch brands** (Noise, boAt, Titan and others): not confirmed that they share data. Buy and test three before promising anything 🟡.
- **Google Fit and the old Fitbit link are ending or gone** ✅. We do not build on them.
- Health Connect has no place for doses, and for symptoms only on the newest Android 📰. So EMD keeps its own.

---

## 7. Reminders and the morning brief

<table><tr>
<td><img src="plan/img/app/brief.webp" width="190" alt="Morning brief"><br><b>Brief</b><br>At most 5 lines</td>
<td><img src="plan/img/app/briefAsk.webp" width="190" alt="One quick question with three answers and Skip"><br><b>Questions</b><br>Inside the brief, each can be skipped</td>
<td><img src="plan/img/app/reminders.webp" width="190" alt="All reminders in one list with switches"><br><b>Reminders</b><br>All in one place</td>
<td><img src="plan/img/app/weekly.webp" width="190" alt="The week: doses, what got better, what slipped, one change"><br><b>Week</b><br>One change, not ten</td>
</tr></table>

```mermaid
flowchart LR
  R["7:00 AM<br/>Your brief is ready"] --> T[Tap, unlock] --> B["Last night as a ring, then<br/>at most 5 lines"] --> Q["At most<br/>3 questions"] --> D[Day goes on]
  D --> M["Time to measure"] --> L[Log in 2 taps]
  M -->|no answer| S[Once more<br/>after 20 min] -->|still none| W[Shown as not marked]
```

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| RM-01 | One morning brief a day, at a time the person picks. Last night as a ring, then at most 5 lines in this order: alert, due before noon, message from the clinic, late check-up, one research note a week. Then at most 3 questions, each can be skipped | 1 | Built on the phone, also offline. The person picks the questions. Start: sleep and energy 🟡 |
| RM-02 | Any measure or medicine can have a reminder: time, days, one repeat | 1 | Rings in flight mode, within 1 minute where the phone allows exact alarms. Without them we measure the delay on the 6 test phones and say it in the app. An iPhone holds only the next 64, so 5 a day run out after about 5 days unless EMD is opened. The app says this when a reminder is set, and the last one says it again |
| RM-03 | The lock screen never shows a medicine, a reading or an illness | 1 | Every text is checked in the build |
| RM-04 | Quiet hours. Only medicine reminders may pass, if the person says so | 1 | Nothing else rings between the two times |
| RM-05 | EMD never holds back a reminder the person set, within what the phone allows (RM-02). On top of them EMD sends at most 6 notifications a day, the rest waits for the brief | 1 | Test with 10 own reminders and 10 messages: 10 ring, 6 come, 4 wait |
| RM-06 | "Test on this phone", with steps for phone brands that stop reminders | 1 | Tested on 6 cheap Android phones |
| RM-07 | Three days without an answer: ask "Stop this one?" | 1 | Nothing is switched off without a tap |
| RM-08 | A missed dose says "Not marked". Never "take it now" or "skip it" ⚕ | 1 | No other text exists for a missed dose |
| RM-09 | The visit page adds medicine times, the day 3 check-in and the next visit to the phone's calendar, for people without the app. The entry says "Medicine time" or "Check-in", never a medicine or an illness | 1 | One tap adds. The series ends with the course, and the page shows how to delete it earlier |

---

## 8. New research

<table><tr>
<td><img src="plan/img/app/research.webp" width="190" alt="Two new studies and safety notices"><br><b>New research</b><br>Matched on the phone</td>
<td><img src="plan/img/app/researchDetail.webp" width="190" alt="One study: what it found, how sure it is, how many people"><br><b>One study</b><br>How sure, in how many people</td>
</tr></table>

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| RS-01 | Notes that fit the conditions and medicines the person listed, chosen on the phone | 2 | Our server cannot tell who saw what |
| RS-02 | Only a guideline, a review of many trials, or a trial with 300 people or more 🟡 ⚕. How sure it is comes from the source's own grade, else the note says "Not graded" | 2 | Every note lists its type, its size, its grade and its link |
| RS-03 | Each note says in plain words: what was found, how sure, in how many people, how many from India, what is not known | 2 | A person who finished class 8 can explain it back |
| RS-04 | A clinician signs every note. Name and date are shown ⚕ | 2 | Nothing unsigned leaves the build |
| RS-05 | At most one research note a week in the brief | 2 | Counted in a test |
| RS-06 | A regulator's safety notice, matched on the phone to the person's medicines, stands in the next brief. The step is always "ask your doctor or pharmacist. Do not stop on your own" ⚕ | 2 | Signed and in the file within 2 working days after it came out 🟡 |
| RS-07 | No brand names, no new medicine to ask for, no sponsor. The law on medicine adverts is wide ✅ ⚖ | 2 | A word check blocks the build |
| RS-08 | A retracted study disappears, with a note to those who saw it | 2 | Gone within a day of the phone being online. A phone offline for 7 days hides all study notes until it can check |

**Cost:** a few rupees a month for the machine 🟡. The real cost is a clinician's hour a week.

---

## 9. AI assistants

<table><tr>
<td><img src="plan/img/app/aiAccess.webp" width="190" alt="One assistant can read medicines and lab results for 6 more days"><br><b>Who can read</b><br>By topic, with an end date</td>
<td><img src="plan/img/app/onPhone.webp" width="190" alt="What runs on this phone, and backup switched off"><br><b>On this phone</b><br>What stays here</td>
</tr></table>

A patient can connect their own AI assistant through MCP, the standard plug for this. How it works: [architecture, section 9](architecture.md#9-ai-assistants-mcp).

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| AI-01 | The person picks topics and an end date. 7 days by default, 30 at most | 2 | Nothing is ticked for them |
| AI-02 | Read only. A new reading or reminder arrives as a draft to accept | 2 | No tool can sign, pay, share, delete or change a consent |
| AI-03 | Stop works on the next call | 2 | Tested with no delay |
| AI-04 | Every read is in "Who saw your records" | 2 | The person sees it within a minute |
| AI-05 | The consent says: "What it has read cannot be taken back" and names the company ⚖ | 2 | Shown above the yes button, before any topic is shared |
| AI-06 | Never for a child's record | 2 | The choice is not there |

---

## 10. The clinic loop

The first thing we sell. **A patient reaches EMD in two ways only: the app or the website.** No WhatsApp, no SMS ([decisions 26 and 27](decisions.md)). One exception, only when a phone number must be proven: the person sends us one ready message ([decision 29](decisions.md)).

<table><tr>
<td><img src="plan/img/app/pxBook.webp" width="190" alt="The clinic's booking page: one doctor, three free times"><br><b>1 · Book</b><br>App or web page</td>
<td><img src="plan/img/app/dxToday.webp" width="190" alt="The doctor's queue for today"><br><b>2 · Queue</b><br>Who is next, who needs me</td>
<td><img src="plan/img/app/dxPatientTrack.webp" width="190" alt="The doctor's view of what the patient tracked"><br><b>3 · Look</b><br>What changed since last time</td>
<td><img src="plan/img/app/dxConsult.webp" width="190" alt="Doctor dictating"><br><b>4 · Speak</b><br>One short voice note</td>
</tr><tr>
<td><img src="plan/img/app/dxRx.webp" width="190" alt="Prescription to check, with open points"><br><b>5 · Check, sign</b><br>Open points lock the button</td>
<td><img src="plan/img/app/pxVisit.webp" width="190" alt="Visit summary for the patient"><br><b>6 · Patient sees it</b><br>By time of day</td>
<td><img src="plan/img/app/pxCheckin.webp" width="190" alt="Day 3 check-in"><br><b>7 · Day 3</b><br>Better, same, worse</td>
<td><img src="plan/img/app/dxInbox.webp" width="190" alt="Follow-ups sorted by worry"><br><b>8 · Worry first</b><br>Call, or offer a visit</td>
</tr></table>

```mermaid
flowchart TD
  S[Doctor signs] --> H{Has the app?}
  H -- yes --> Q["Day 3 app notice:<br/>Dr. Nair is checking on you"]
  H -- no --> G{Scans the QR code<br/>at the clinic?}
  G -- yes --> P["Web page: prescription,<br/>get the app, or add<br/>day 3 to the calendar"]
  G -- no --> L[Helper's call list]
  Q & P & L --> R{Answer?}
  R -- no --> N["After 24 h: one app nudge,<br/>or the call list without the app"] --> NR["Shown as no reply,<br/>never as fine"]
  R -- yes --> T[Translate] --> F{Red-flag word<br/>or worse?}
  F -- yes --> U[Top of the list, alert to the doctor<br/>patient sees the 112 line]
  F -- no --> V[Routine, checked in one go]
  U & V --> W[Doctor decides: call, advice, visit]
```

**Three things that differ from the first draft:** patients use the app or the website, never WhatsApp; the QR code asks for the year of birth before it shows anything; the doctor's laptop view comes with the first version, because Flutter gives it to us 🟡.

**The price of no WhatsApp:** a patient who neither installs the app nor scans the code hears nothing from EMD. Only the clinic can call. So we count scans from day one. Target 70% 🟡. If it is under 50% after 4 weeks, we look at the decision again.

### Set-up and front desk

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| FR-01 | Doctor signs up with Google, Apple, a passkey or an email code, then name, registration number, council, clinic, fee, hours | 1 | Empty queue in 10 minutes |
| FR-02 | Registration checked by a person against the register. Number on every prescription | 1 | No check, no signing |
| FR-03 | Booking link and QR code for the door | 1 | Opens the booking page, nothing to install |
| FR-04 | First signed prescription within 24 hours | 1 | Counted as "live" |
| FR-05 | Bring existing patients from a file | 2 | 100 rows, errors listed |
| FR-10 | Book in the app or on the clinic page (name and phone, no account), inside the doctor's hours | 1 | No double booking. One open booking per number |
| FR-11 | UPI link, paid or due in the queue. Pay at the clinic is fine | 1 | Pressing twice pays once |
| FR-12 | Walk-in with 3 fields | 1 | In the queue at once |
| FR-13 | Visit reminder with a "move" button: app notice, or a calendar entry that opens the page | 1 | Moved without a call |
| FR-14 | Cancelled and missed visits are counted | 2 | The month shows both numbers |

### Consult and prescription

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| FR-20 | Allergies in red, conditions, medicines, last results, and the shared tracking page | 1 | Allergies always in view |
| FR-21 | Doctor's dictation in Hindi, English or both. Consent noted first. Kept on the phone when the network drops | 1 | 3 minutes on weak 4G, nothing lost |
| FR-22 | Draft holds only what the doctor said. Each line shows its words | 1 | No line without a source |
| FR-23 | Edit by tap or voice. Drug list with Indian brand and generic names | 1 | Every edit is logged |
| FR-24 | Allergy and double-medicine check. The doctor decides ⚕ | 1 | A known allergy blocks signing until settled |
| FR-25 | Check and sign makes a PDF and a structured record | 1 | Patient can open it within 30 seconds |
| FR-26 | Audio is deleted at signing, and after 7 days if nobody signs 🟡 ⚖ | 1 | Both are tested, also at the speech service |
| FR-27 | Doctor sets targets, such as fasting sugar under 130 | 1 | The patient's app uses them the same day |
| FR-28 | Templates and favourites | 2 | A usual prescription in 3 taps |
| FR-29 | Queue, record, check and sign on a laptop, in the browser | 1 | Works in Chrome and Edge at 1280 px. Dictation with a weak network stays on the phone app |

### Follow-up

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| FR-37 | **QR code after signing**, on the screen and on the printed prescription. Works once, for 24 hours, and asks the year of birth, 3 tries 🟡 ⚖. Sign-in keeps the page. The day 3 calendar entry opens only the check-in question, asks the year of birth and shows no record | 1 | Prescription open in 30 seconds, nothing installed |
| FR-38 | **Call list** for the helper: patients with no app and no scan, due today, and web-only patients who did not answer within 24 hours 🟡 | 1 | Every such patient is on it, with a tap to call |
| FR-30 | Next visit set at signing. A nudge 2 days before | 1 | Booked in 2 taps |
| FR-31 | Medicine reminders from the prescription: the app rings, or the phone's calendar without the app | 1 | In the app, one tap removes them all |
| FR-32 | Day 3 check-in. The doctor can change the day or switch it off | 1 | No message on a day that is switched off |
| FR-33 | A red-flag answer reaches the doctor's phone in 1 minute, day and night | 1 | Not opened: it rings again at 2 minutes, the clinic's second contact at 5 🟡 ⚕, until someone taps "seen". No internet on the doctor's phone shows a red bar |
| FR-34 | No answer: one app nudge, or the call list without the app, then "no reply" | 1 | Never more than two notices |
| FR-35 | Refill requests go to the doctor, never by themselves | 2 | No refill without a doctor's tap |
| FR-36 | Test reminders and results by photo | 2 | The photo reaches the doctor's inbox with the right visit |

### Shared record

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| FR-40 | Doctor and patient see the same record. A change after signing makes a new version | 1 | Nothing is overwritten |
| FR-41 | Every consent has who, what, why, until when. Stop works on the next request | 1 | Tested with no delay |
| FR-42 | The patient sees every opening of the record | 1 | Within a minute |
| FR-43 | A parent keeps a child's records and medicines, after a check. No tracking ⚖ | 2 | No child profile without a checked adult ⚖ |
| FR-44 | Take my record out | 1 | PDF from the first clinic. FHIR in Phase 2 |
| FR-45 | Ask to erase, correct or complain. A named person answers | 1 | Due date on every request |

### Platform

| ID | Requirement | Phase | Accepted when |
|---|---|---|---|
| FR-50 | A wall per clinic, in the database | 0 | Clinic A asks for clinic B's patient and gets nothing |
| FR-51 | Every read and write is logged. The log cannot be edited | 0 | Changing one old row raises an alert the same night |
| FR-52 | Leak drill: 6 hours to CERT-In, then patients, clinic and the Board ⚖ | 0 | Drill done before the first real patient |
| FR-53 | Roles: doctor, helper, patient. Caregiver comes with family in Phase 2. A helper never opens a prescription | 1 | A test per role |

---

## 11. Safety and AI rules

1. **AI writes down, sorts and quotes. It never decides.** No diagnosis, no dose, no treatment advice.
2. **The doctor signs every line.** Nothing clinical goes out by itself.
3. **Rules first, model second.** Alerts compare a reading with a target somebody set. Red flags are a fixed word list that a clinician signed ⚕. They work with every model switched off.
4. **Missing is not fine.** No reply, no reading and an old reading all say so.
5. **112 is on every screen that asks how someone feels.** It is a phone call, not a message to us.
6. **A worrying answer never ends in a chart.** It ends in a person: 112, the doctor, or a helpline ⚕.
7. **A person confirms what a model read.** The original sits beside it.
8. **People are told when AI was used**, and can switch it off.
9. **No training on patient data.** That would need a new, separate yes ⚖.
10. **Test before release:** 200 made-up dictations and 300 lab reports from many labs, labelled by two doctors. Red flags caught 95% or more 🟡. Drug and dose are counted before the doctor touches the draft, and the target is set after the first test ⚕. After the doctor's check: none wrong.

---

## 12. Privacy and law

The full map is in [Rules and compliance](plan/compliance.html). This is what the tracker adds. Not legal advice ⚖.

| Question | Tracker, on the phone | Backup or sharing | Clinic loop |
|---|---|---|---|
| **EMD's role** | Likely fiduciary: EMD decides how the app works ⚖ | Fiduciary | Likely processor for the clinic ⚖ |
| **Purpose** | Show the person their own health | Restore a phone, or show one doctor or assistant | Treatment and follow-up |
| **Consent** | Notice at first open, one yes per type of data | A separate yes, with an end date | Asked by the clinic, check-ins separate |
| **Who can open it** | The person only | The one named | The clinic's care team, by role |
| **Kept for** | Until the person deletes it | Sharing until its end date, backup until it is switched off. Logs at least one year ✅ | Locked, no end date until a lawyer sets one ⚖ |
| **Log** | Not needed, it never leaves | Every opening | Every opening |

**1. Keep the free tracker outside the medical device rules.** The final guidance of India's regulator is dated 21 July 2026 ✅. Two ways to stay out: an app for "regular tracking and fitness purposes" that names no disease 📰, or one that only stores and shows information 📰. Each function is judged by itself 📰.

| Function | Likely side of the line ⚖ | What we do |
|---|---|---|
| Log, charts, reminders | Outside: plain logs 📰, charts and reminders 🟡 | Phase 1 |
| "Above the target you or your doctor set" | Unclear 🟡. One guide counts blood pressure logged "for clinical alerting" as inside 📰 | Phase 1, neutral words, no built-in range. **No alert ships before the written opinion.** Fallback: value and target side by side |
| "Your readings suggest high blood pressure" | Inside 📰 | Never |
| Sorting replies by worry | Likely inside 🟡 | Its own part, so it can be licensed or switched off. Fallback: newest first |
| PHQ-9, GAD-7 | Inside, if the app says what the score means. That holds in a doctor's app too 📰 | Phase 2, only when a doctor asks. EMD shows the answers and the sum, no label such as "moderate" |
| Research notes picked by condition | Unclear 🟡 | A separate part, off until the lawyer has answered. Phase 2 |

- **Trade-off:** the app sounds less clever than rivals, because it never says what a reading means. In return it can likely start without a licence ⚖.
- We have read law firms on this, not the guidance's own words on trackers. **The lawyer reads it before we fix the alert words.**

**2. Adults only at the start.** The privacy law bans tracking or watching the behaviour of anyone under 18. The health exception names clinics and health workers ✅. That it does not cover an app like ours is our reading 🟡 ⚖. A parent can keep a child's records and medicines. Trends, brief and nudges stay off.

**3. Dates.** The main duties start on 13 or 14 May 2027 ✅, with fines up to ₹250 crore ✅. We plan for the 13th.

**4. The stores.** Google Play wants a clear reason for each health type we read, no ads built on it, no sale of it, and the line "not a medical device" on the store page ✅. Apple allows dose calculators only from approved bodies ✅, one more reason why EMD never works out a dose.

**5. The national health network (ABDM).** To be an official health record app takes about 158 test cases, one more step to read other hospitals' records, and a security audit for each platform 📰. So it has its own gate in Phase 2, or we go through a partner.

---

## 13. Money

**The patient app is free.** No ads, no data sale, no fee.

**The doctor pays ₹2,499 a month to start 🟡** (before 18% GST).

| Cost per doctor a month 🟡 | ₹ | How |
|---|---|---|
| Speech | 404 | 550 visits × 1.5 minutes × ₹0.49 ✅, before GST |
| Language model | 412 | 550 visits × ₹0.75 🟡 |
| Messages: app notices, calendar entries | 0 | No WhatsApp, no SMS |
| **Before hosting** | **about 816** | |
| Hosting | 12,150 ÷ number of doctors | [architecture, section 12](architecture.md#12-what-it-costs) |

| Paying doctors | Hosting each | Left from ₹2,499 | Margin |
|---|---|---|---|
| 5 | ₹2,430 | −₹747 | loss |
| 10 | ₹1,215 | ₹468 | 19% |
| 25 | ₹486 | ₹1,197 | 48% |
| 100 | ₹122 | ₹1,561 | 62% |

- **Break-even is 8 doctors**, 30% margin comes at 14. Before salaries, tax and sales cost.
- **The price is a stretch.** Eka Care asks ₹16,999 a year (₹1,417 a month) ✅ and the government's clinic app an estimated ₹299 to ₹499 ✅. At a ₹400 fee, 8 extra visits a month pay for EMD 🟡.
- **Cut cost first where it is big:** shorter dictation, the government's open-source speech tool as a test ✅. Speech and the language model are now the whole running cost.
- **Every paid service has to earn its place.** The list, with keep or drop: [architecture, section 12](architecture.md#12-what-it-costs).

Prices for clinics, hospitals and chains: [plan, section 11](plan/index.html#pricing).

### Who else does this

| App | Has today | Price | What it means for us |
|---|---|---|---|
| **Eka Care**, the closest rival | Records, ABHA, trackers, reminders and an AI bot in one app, plus a clinic app ✅ | Free, extras ₹49 a month or ₹449 a year ✅ | It holds both halves. We must win on the loop after the visit |
| **Aarogya Setu 2.0**, government | Records, vitals, reminders, report reading, watch data, booking ✅ | Free ✅ | Keeping records cannot be what we sell |
| **MyTherapy** | Alarms, over 20 measures, a report for the doctor, Hindi ✅ | Free with ads, ₹99 or ₹999 without ✅ | The reminder app to match |
| **Medisafe** | Reminders | Paid outside the US, $4.99 a month ✅ | Being free is not enough: MyTherapy is free too |
| **Apple Health**, new in December 2026 | Free daily insights and lab values ✅ | Free, no Hindi ✅. Only newer iPhones, some parts need a watch 📰 | On those phones a summary alone is not special |
| **Google Health** coach | AI coach for Fitbit and Pixel, also in Hindi ✅ | ₹499 a month or ₹4,999 a year ✅ | A coach is not our edge |
| **ChatGPT and Claude health** | Read phone health data | US only ✅ | Claude lets even free users add one outside server ✅. That is our way in |
| **Ultrahuman**, Indian ring maker | An MCP server: read only, by topic, can be taken back ✅ | Needs their device | Proof that people can be given this. It covers only their own data |

- **Common in the big apps 🟡:** steps, sleep, vitals, an AI helper. Reading lab reports is becoming normal.
- **We must match:** data that comes by itself, one calm summary, free reminders, lab trends, the family's adults, one page for the doctor, good Hindi.
- **What still looks open 🟡:** an AI assistant that may read clinic, ABHA and home data together, by topic, until a date. And research notes that fit a person's own illness: Cochrane has some summaries in Hindi ✅, nobody we found matches them to a person. We searched only a little, and Eka could close the first gap fast.
- **So the edge is not a feature.** It is the patient's own doctor in the loop.

---

## 14. How we know it works

All targets 🟡, never on a child's profile. **How we count the tracker:** after a separate yes, the app sends once a week only counts: brief opened, readings logged, reminders due and rung, doctor page shown. No name, measure or value ⚖.

| Tracker | Target | Clinic loop | Target |
|---|---|---|---|
| Opens the brief on 4 of 7 days, after 4 weeks | 40% | First signed prescription in 24 hours | 80% of doctors |
| Logs at least one reading a week, after 8 weeks | 35% | Drafted by voice | 60% of prescriptions |
| Reminders that rang within the limit | 98% on tested phones | Patients with the app, or who scan the QR code | 70% |
| | | Check-in answered | 50% |
| Shows the doctor page at a visit | 1 in 5 | Red flags caught on the test set | 95% |
| A topic looks fine while an alert is open | 0, always | Unsigned prescription sent | 0, always |
| Health words on a lock screen | 0, always | Paying doctors 90 days after the start | 10 |

**Phase 1 is done when:** 10 doctors pay, the red-flag target is met, there was no safety incident, and 100 people used the tracker for 4 weeks.

---

## 15. Risks

| Risk | What we do |
|---|---|
| **Two products at once for a small team** | The tracker gets one small version. The clinic loop decides the order of work |
| Nobody has asked a doctor yet | 5 to 10 interviews before the backend. Kit is ready: [interviews/guide.md](interviews/guide.md) |
| People stop tracking after two weeks | Data that comes by itself first, few questions, one brief, a doctor who looks at it |
| Phones kill reminders | Test button, brand steps, honest words. Not sold as a safety net |
| Sorting replies, or alerts on readings, count as a medical device | No built-in ranges, no illness named ([section 12](#12-privacy-and-law)). Written legal opinion before Phase 1 ⚖. Fallback: show the target and the value, no alert |
| A wrong target | Doctor's target first, a target far from the usual asks "Are you sure?" ⚕, and the screen names who set it |
| The government app adds tracking | Lead with the patient's own doctor. It has no loop back to a private clinic 🟡 |
| Health data on a lost phone | App lock, encrypted database, nothing on the lock screen |
| An AI assistant shares what it read | Few topics, short time, plain warning before the yes |
| **A patient neither installs nor scans, so nothing reaches them** | The helper shows the code before the patient leaves, then the call list. We count scans |
| An urgent alert is missed, as there is no SMS behind it | It rings again, then goes to the second contact and the desk. Tested on cheap phones before release ⚕. If alerts are missed, SMS comes back for this one case |
| Speech and the language model cost more than the price allows | Margin table above, limits per clinic |

---

## 16. Open questions

**For the founder**
1. Yes or no to Flutter for the apps ([decision 16](decisions.md)).
2. Can you introduce 5 to 10 doctors? Everything about "doctors want" is a guess until then.
3. Is a solo clinic the right first customer, or is a hospital already waiting?
4. Who is on the team, and how many hours a week? Dates come after this.

**To find out ourselves**
- Do Noise, boAt and Titan watches share data with Health Connect? Buy three and test.
- How well do phone tools read Indian lab reports? Test on 100 made-up ones.
- How well do reminders ring on six cheap phones? Google gives a medicine app no exact alarms by itself, the person has to allow them ✅.

---

## 17. For the experts

**Lawyer ⚖** (brief: [reviews/lawyer-brief.md](reviews/lawyer-brief.md)). New since that brief:
- Do alerts on a person's own readings count as medical device software, when the person or the doctor set the target? And colours against the range on a lab sheet?
- PHQ-9 in the clinic loop: does putting a worrying answer on top of the doctor's list make it a device, if EMD gives no label?
- May an adult record a child's readings at all, if the app shows no trend?
- Backup that EMD cannot open: is EMD still the fiduciary for it, and how do erase and the one-year rule apply?
- An AI assistant abroad reads the record because the patient connected it: is that EMD's cross-border transfer?
- Research notes: could one be read as advertising a medicine?

**Clinician ⚕** (brief: [reviews/clinician-brief.md](reviews/clinician-brief.md)). New since that brief:
- Minimum readings and "how often" for the 30 measures of Phase 1, and the numbers that catch a typing slip.
- Words for off target and old, how many readings make an alert, and the step after it.
- Check-up dates by age and condition, for India.
- Who signs the research notes, and what to do when a source gives no grade.
- The safe path after a worrying answer in a mood questionnaire ([section 6.3](#63-standard-questionnaires)), and when to show 14416 after many low-mood days.
