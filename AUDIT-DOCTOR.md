# Audit of EMD Doctor

_1 January 2027. Build 8 ([PR #23](https://github.com/infroid/emd/pull/23), `cea67dd`), with made-up data and a pretend server. The findings describe build 8. What was built since then is marked ✅ and listed [below](#built-since). This goes on from [`AUDIT.md`](AUDIT.md), section 1, and its numbers: D1 to D23 are there, D24 to D66 are new here._

## Short answer

**The app looks finished and is easy to use. It is not safe yet for a real patient.** Pages are calm, quick to read, and no button crashes. But a patient's visit, file, reports and follow-ups are separate copies that do not know each other. So the app can open the wrong person, and today's prescription never reaches the file.

43 new findings: **14 stop** a real day or could harm somebody, 20 slow the doctor down, 9 are about the look.

| Judged for | Out of 10 | Why |
|---|---|---|
| Ease of use | 8 | One question on each page, one main button, next patient always on top |
| Look | 7 | One family of soft shapes and own 3D objects. Held back by wrong pictures (D58) and some half-empty pages (D66) |
| Links and buttons | 9 | 187 page openings, no crash, nothing that does not open. 3 ways lead to an empty page (D39, D40) |
| Right logic | 4 | The 14 findings below |
| Words | 8 | Short and plain. Some help texts name pages that do not exist (D50) |
| Access for all | 7 | Contrast, sizes and keys are good. Large letters break some words (D61) |

_The marks are my judgement, not a measurement._

**Fix these first**

1. **One record for each patient** behind visit, file, reports, refills and follow-ups (D24 to D29). This is the root of 10 findings.
2. **One medicine check in every place where a dose is written**, and it never says "No clash" about a name it does not know (D30 to D34).
3. **The clock.** A time of death and a corrected lab report are 5 h 30 min too early (D37). Small fix.
4. **Name and bed number** of the open patient on the computer's round (D35). Small fix.
5. **The wrong pictures** (D58): an ECG shown as a chest X-ray, an ultrasound shown as a QR code.

## Built since

1 January 2027, after Aman's yes to the serious faults. For build 9, not on a phone yet. All 14 that stop a day or could harm somebody are built, and each has a test.

| No. | What the doctor has now |
|---|---|
| D24, D25 | A visit knows its patient by an id, not by name or phone. Two people on one phone have two files, and the app asks which of them it is |
| D26 | One answer for allergies and medicines on every page, also at the counter and on the ward |
| D27 | A signed prescription is in the file at once, with what stops and what goes on. Patients seen today stand in a list |
| D28 | An answered report moves to the file, with who saw it and when |
| D29 | A dangerous value stands on the visit, the file and the refill until somebody has dealt with it. A refill that is not in the file asks first |
| D30 | Three answers for a name: a clash, nothing found, or **"Name not known, not checked"**. Then the app asks what is inside ⚕ |
| D31 | A correction goes through the same check. Diagnosis, tests, advice and next visit can be corrected too |
| D32 | 14 medicines have a highest dose for a day, from Indian sources. More needs a reason that stays in the record. A child shows mg for each kg. All others say "Dose not checked" ⚕ |
| D33 | Name and age before the signature. In an emergency: "Unknown man" or "Unknown woman", with a guess of the age ⚖ |
| D34 | A ward dose is a number with a unit, with the same check as in the clinic. The doctor reads the list before signing. A changed order runs until the new one is signed ⚕ |
| D35 | Name, age and bed on top of the right side, and a tick at the open row |
| D36 | After a signed paper the bed leaves the round, and only the paper opens. After a death all orders end at once. In all other cases they run until the patient leaves the bed, so that nobody misses a dose while they wait ⚕ |
| D37 | Indian time everywhere, built with the nurse's app ([PR #28](https://github.com/infroid/emd/pull/28)) |

The limits and names with their sources: [`dose-limits.md`](docs/findings/dose-limits.md). They wait for a clinician. Aman's word of 1 January 2027: use the well established limits in India until one is found. What else a person has to decide: [`app/OPEN.md`](app/OPEN.md).

Found on the last look and built too: a weight or sugar from an earlier visit no longer counts as today's, neither for a child's dose nor on the signed prescription, and a child's value past the limit for the age is marked while the doctor types ⚕.

The other 29 findings (D38 to D66) are open.

## Where the doctor's day breaks

```mermaid
flowchart LR
  A[Add or pick a patient]:::no --> B[Start the visit] --> C[Talk, vitals]:::part --> D[Check each line]:::no --> E[Sign, print]:::part --> F[Patient's file]:::no
  F --> G[Reports come in]:::no --> H[Follow-ups, refills]:::part --> A
  classDef no fill:#f7c9c9,stroke:#b22,color:#000
  classDef part fill:#fbe6b8,stroke:#a70,color:#000
```

Red: can go wrong for the patient. Yellow: works, with gaps.

| Setting | A normal day? | What stops a real one |
|---|---|---|
| Own practice | With the sample patients, yes | D24 to D33 |
| Small clinic | Same as above, without the money pages (right) | D24 to D33, D49 |
| Hospital | Yes, on a phone. On a computer with care | D34, D35, D36, D37 |
| Home visits | Yes | D24 to D33, D51 |
| Lab reports | Yes. The strongest part: call, read back, sign, correct | D37 |
| Scans | Yes | D58, D65 |

## How to read this

- **Stops, Slows, Later** and **Phase** mean the same as in [`AUDIT.md`](AUDIT.md#how-to-read-this).
- ⚕ a clinician decides. ⚖ a lawyer decides.
- Each finding was seen in the running app. Where it was only read in the code, it says _code_.

## Findings that stop

### The app mixes patients up, or forgets

| No. | Phase | What the doctor meets | Complete when |
|---|---|---|---|
| ✅ D24 ⚕ | 1 | **Same name, wrong patient.** I added "Sunita Deshmukh, 30" and pressed _Start the visit_. The visit of the other Sunita, 52, opened, with her recording and her penicillin allergy. The button looks for the name (`start_visit.dart:42`) | The visit is found by the patient's id. Two people with one name can be told apart by age and phone |
| ✅ D25 ⚕ | 1 | **Two people on one phone share one file.** Lata Shinde, 40, with a penicillin allergy, then Omkar Shinde, 42, on the same number. Pressing Lata opens Omkar's file: "Allergies not recorded". Families often share a phone. The phone number is the file's id (`records_controller.dart:235`) | Each person gets an own id. The app asks "Same person, or family?" when a number is known |
| ✅ D26 ⚕ | 1 | **The file and the visit do not agree.** Meena's file says "No known allergies" and lists levothyroxine. Her visit says "Allergies not recorded" and "Nothing recorded yet". Same for Rohit, Kavya and Arjun. Sunita's allergy, taken away in the visit, stays in the file | One record. A change in one place shows in the other at once |
| ✅ D27 | 1 | **Today's signed prescription is nowhere.** After _Next patient_ the file still ends on 22 May, and "Takes now" shows the old Metformin dose. It cannot be opened, corrected or printed again, and there is no list of patients seen today. Help says "Open the patient, then the visit, then Correct". Reopens [D2](AUDIT.md#findings) | The visit is on top of "So far", "Takes now" is today's list, and _Today_ has "Seen, 6" |
| ✅ D28 ⚕ | 1 | **An answered report is gone.** After _Seen_ or _Tell the patient_, today's HbA1c of 8.1 is not in Reports and not in the file | It moves to the file, with who saw it and when |
| ✅ D29 ⚕ | 1 | **A potassium of 6.2 is known on one page only.** Rohit's visit does not mention it. In Follow-ups, _Routine_, a refill of Telmisartan for Rohit is approved in three presses without a word. He also takes Ramipril, and Telmisartan is not in his list. Both can [raise potassium](https://www.drugs.com/monograph/micardis.html). After "Stopped a medicine: Ramipril" the file still says "Takes now: Ramipril" | An open dangerous result shows in the visit, the file and each refill. A refill of something not on the list asks first |

### The medicine check is missing, or says too much

| No. | Phase | What the doctor meets | Complete when |
|---|---|---|---|
| ✅ D30 ⚕ | 1 | **"No clash" for a brand the app does not know.** Mox 500 is amoxicillin. For Sunita, allergic to penicillin, the page says "Penicillin, family and brands: No clash", and it can be signed. On the ward, Cotrim DS for Kavita, allergic to sulfa, is taken in silence. The code's own rule: the apps "never say that there is no clash" (`medicine_check.dart`). Goes on from D1 and D23 | Three answers: clash, nothing found in the list, **name not known, not checked**. The third one is amber and asks for the ingredient |
| ✅ D31 ⚕ | 1 | **Correcting a signed prescription checks nothing.** Mox 500 and a second metformin (Glycomet) were signed as version 2. Only medicines can be corrected, not the diagnosis, tests, advice or next visit (_code_) | The same check as for a new one, and every line can be corrected |
| ✅ D32 ⚕ | 1 | **No dose is checked, and the app does not say so.** Signed without a question: Paracetamol 6500 mg, 4 tablets, 4 times a day, which is 104 g a day. The usual limit for an adult is [4 g](https://medicalguidelines.msf.org/en/viewport/EssDr/english/paracetamol-acetaminophen-oral-16684400.html). For Kavya, 24.5 kg, 2 tablets of 1000 mg twice a day went up to _Sign_, where the same source gives 60 mg for each kg a day, about 1.5 g | Until there is a list: "Doses are not checked" beside "Clashes between medicines are not checked". For a child the page shows mg for each kg. Then a highest dose for each ingredient |
| ✅ D33 ⚕ ⚖ | 1 | **A prescription is signed for "The patient".** The walk-in without a name and age got one | Name and age before signing. An emergency gets its own way |
| ✅ D34 ⚕ | 3 | **A ward dose is free text.** "Ceftriaxone banana" was ordered and signed in one press. _Sign 3 orders_ shows no list to check first. When an order is changed, the old one stops at once while the new one waits for the signature: a gap in the treatment | Number and unit, as in the clinic. Signing shows what is signed. The old order runs until the new one is signed |

### The ward and the clock

| No. | Phase | What the doctor meets | Complete when |
|---|---|---|---|
| ✅ D35 ⚕ | 3 | **On a computer the round does not say whose bed is open.** The right side shows oxygen, allergy and _Seen today_ without name or bed number, and the list does not mark the row. _Patients_ does mark it. The phone is fine, and a new order names the patient | Name, age and bed on top of the right side, and the row marked |
| ✅ D36 ⚕ | 3 | **After "Has died" is signed, the same page offers "Send home", "To another ward" and "Has died".** The patient stays on the round and the orders go on. After Arun's discharge is signed, his bed still offers "Send home" | The bed leaves the round, all orders end, and only the papers can be opened |
| ✅ D37 ⚕ ⚖ | 3 | **Times are 5 h 30 min too early.** At 1:05 PM the time of death is filled in as 7:35 AM (`leave_lines.dart:57`), and a corrected lab report is stamped 7:35 AM (`value_list.dart:29`). An operation can be moved to 10:30 AM, two hours ago, without "This time is over" (`operation_sheet.dart:75`). The hour is read from world time, not Indian time. A real build does the same, because its clock also gives world time (`clock.dart:11`). Other apps have the same slip, **doses given by a nurse** among them: see the audit of the Nurse app, [PR #28](https://github.com/infroid/emd/pull/28) | Use `minuteOfDay`, which is there already (`india_time.dart`), everywhere, and a test that forbids `.hour` on a raw time |

## Findings that slow

| No. | Phase | What the doctor meets | Complete when |
|---|---|---|---|
| D38 ⚕ | 1 | Two lines of Metformin: the list says "One medicine is on it twice", "What was checked" says "Same medicine twice: No" | One answer |
| D39 | 1 | **The big ring on _Today_ is a dead end for everybody but Sunita:** "This page is not shared" | Opens the patient's file when no readings are shared |
| D40 | 1, 3 | _Growth_ of a new child opens "No one found". The notice "Suresh Patil is on the ward now" opens a round without Suresh Patil | Each opens what it names |
| D41 ⚕ | 1 | **Swapped BP is saved.** 86 over 138 gets only "Outside the usual range". A target of upper under 80 and lower under 140 is taken. Leaving the plan without _Save_ drops the targets silently | "Is it the other way round?", and a question before leaving |
| D42 | 1 | **Follow-ups does not know the queue.** It offers Arjun a visit at 2:15 PM, though he sits in the queue for 1:15 PM. After Sunita's visit her follow-up still waits. The home doctor offers the same 2:15 PM while on the road | "Is here today, 1:15 PM" in place of the offer |
| D43 ⚕ | 1 | **Two chats for one patient.** Follow-ups has one thread, _Write_ in the file another. Sunita's "Should I stop the new tablet?" is in the second one and shows only behind the bell | One thread |
| D44 | 1 | **Late or away is told, but not done.** The times in the queue do not move. Pressing it twice leaves two blocks, 1:05 to 1:30 and 1:05 to 2:05. After "Away today", 16 people are told, yet the queue and _Start the visit_ stay. One line reads "Today, until Tomorrow". A leave can start only in the next 6 days | The queue moves, the second message replaces the first, any first day |
| D45 | 1 | At the same moment: "3 waiting" on _Today_, "5 to come" in its ring, "4 waiting" on _Clinic_ | One number, or a word that says what is different |
| D46 | 1 | Visits at 1:00 to 2:15 PM, though the clinic is open 9:30 to 1:00 and 5:00 to 8:00 | Free times come from the opening hours |
| D47 ⚖ | 1 | "Signing is locked" on the registration page, while the doctor signs, and "Checked" in My details | One state. Locked means locked |
| D48 | 3 | _My week:_ a doctor can hand a shift only to ward nurses | The same job only |
| D49 | 1 | Going off duty with patients waiting and a dangerous result open asks nothing | "3 wait, 1 result is open. Who takes over?" |
| D50 | 1 | Help says "Open Staff, then Invite" (it is _Clinic settings, People_) and "Open Me, then Change place" (it is _Where I work_). See D27 for the third | Each answer has a key that opens the page |
| D51 ⚕ | 3 | A home visit can be ended and paid with nothing written. A finished one (Shanta Kale) shows only "Done", no note and no way to add one | One line of note before the end, and the note can be opened |
| D52 | 1 | _Call_ dials the same sample number for every patient, and the on-call doctor and the lab only get a short message on the screen | One way to call, for all |
| D53 ⚕ | 1 | After "Given", a vaccine does not open. Batch and arm cannot be read or corrected, and the arm is not kept at all (_code_, `dx_vaccine_screen.dart:29`). "14 given" has no list. The allergy is not on the page | The card opens, with date, batch, arm and who gave it |
| D54 ⚕ | 3 | Ward orders: stopped ones stay among the running ones. A new order does not say that clashes are not checked. "Dr. Nair, Wed 10 Jun, 10:00 AM" stands under 4 rows in a row | Stopped orders at the end, one line for the time of a group |
| D55 | 1 | The made-up people still disagree (goes on from [A6](AUDIT.md#all-apps)): the AI draft raises Sunita's dose on an HbA1c of 7.4, while 8.1 came in at 11:05 AM. Her weight is 68, 68.4 and 71.4 kg. Glimepiride is new today and already on "day 3". Kavya's mother is Asha and Divya. Three doctors have one registration number | One sheet of sample people that all pages read |
| D56 ⚖ | 1 | **The print.** On a phone the code squeezes the letterhead into five short lines (a computer shows it right). Missing: the doctor's degree, the clinic's address, the patient's address, the total number of tablets. [What is usual](https://medicaldialogues.in/writing-a-prescription-guidelines). Ward papers have no print | The paper looks the same on each screen: letterhead over the full width, code at the foot, the missing lines |
| D57 | 1 | Payments: "2 more" hides only two rows. The month's chart is read out as "last 7 days" and shows 12 | Open from the start, right words |

## The look

**First sight.** The eye goes to one thing on each page, and it is nearly always the right one. Ring, face and name on _Today_ are strong. So are the dial of the dangerous result, the readings from home, the recording dial and the scooter on its way. Nothing looks like a template.

**What holds it back:** pictures that say the wrong thing, pages that are half empty, and a dangerous result that whispers.

| No. | Level | What is seen | Complete when |
|---|---|---|---|
| D58 ⚕ | **Slows** | **Wrong pictures.** ECG: a chest X-ray. Ultrasound and mammogram: a QR code. Walking frame and fitness certificate: a running shoe. Lab tube: a vaccine bottle. Oxygen: a wheelchair. Drip and nebuliser medicines: a tablet. "Has died": a bar chart. Operations: scissors. Breaks the look's own rule 6, "an object stands for one thing" | New objects: ECG strip, ultrasound probe, walking frame, blood tube, oxygen mask, ampoule, inhaler, certificate. Until then the nearest true one, or none |
| D59 ⚕ | **Slows** | **The growth chart misleads.** The usual range is one flat band, 20 to 31 kg, for all years. A normal 4-year-old is drawn far below it | Curves by age, from a source that a clinician names |
| D60 ⚕ | **Slows** | **The dangerous result is the quietest card on _Today_:** grey sign, one small red line, above a huge ring. The red call button comes two pages later | A red mark and _Call_ on the card itself |
| D61 | **Slows** | Small phone (320 wide) with 150% letters: the name in the file gets smaller than the text below it, "Potassi/um" and "Creatinin/e" break, quick answers in the chat are cut off. At 390 wide the name already wraps, because _Home readings_ stands beside it | Name on its own line. Value under the name when there is no room |
| D62 | Later | **Computer:** most pages use the width well, such as _Today_, the visit, the prescription and _Patients_. Six are still a phone page with air around it: file, bed, ward chart, dangerous result, operation, late or away | File: person on the left, the past on the right. Bed: numbers on the left, orders on the right |
| D63 | **Slows** | In Hindi, clinical lines stay English ("Walks with a frame", "1 in the morning"). Patients' answers in Hinglish have no English line for a doctor who does not read it | Both languages for sample lines, "Show in English" under an answer |
| D64 | Later | Small marks with less than the 3 to 1 they need: amber dot in light (2.96), red dot and violet in dark (2.86 and 2.96). White on the lightest corner of the red button: 4.16, needs 4.5 | One step darker or lighter |
| D65 ⚕ | **Slows** | Scan report: "2 pictures" cannot be opened. "Lungs: Usual" can stand beside the summary "Patch, right base" | Pictures open. A finding in the summary asks about the line |
| D66 | Later | Half-empty pages with one list on top: What comes next, Letters, Late or away, My week, Operations. _What comes next_ has only a bare arrow on the bed page | Something to see: the week as a strip, theatre times as a bar |

**Three ideas that would impress a doctor most**

1. **The visit in one look:** the line of the HbA1c, the doses taken and today's report beside the recording dial. All of it exists on other pages.
2. **The round as a ward:** beds drawn in their places, the red one glowing, in place of a list.
3. **Each dose drawn:** morning, noon and night as they are in the draft, also in the file, on the ward and on the print.

## Access for all (WCAG 2.1 AA)

| Check | Result |
|---|---|
| Contrast of text | Pass: 6.65 or more in light, 6.79 or more in dark. One exception, the red button (D64) |
| Contrast of marks | 3 just below 3 to 1 (D64). "Clear edges" under _Me_ draws lines around all keys: good |
| Size for a finger | Pass, 48 or more everywhere |
| Keyboard, in the browser | Pass where tried: the order makes sense, the focus has a clear violet line |
| Typing in screen-reader mode, in the browser | Works now for the sign-in field. This was [A10](AUDIT.md#all-apps). No real screen reader was tried |
| Names for a screen reader | Every key has one. But a value is read without "too high" or "too low", and the ward chart reads its range twice |
| Large letters | D61 |
| Small text | The words in the bottom bar are 11.5, the smallest in the app |
| Less movement | Kept by the project's tests |

## Page by page

Good means: nothing to add to what stands above.

| Page | The doctor comes to | Use | Look |
|---|---|---|---|
| `dxToday` | see who is next | D24, D39, D44, D45 | Strong. D60 |
| `dxConsult` | talk, look, write | D26, D29 | Strong, calm |
| `dxVitals` | write what was measured | D41 | Clear. Last values in grey look like entered ones |
| `dxRx` | check, change, sign | D30, D32, D33, D38 | Good: each line shows what changed. Long |
| `dxPlan` | set targets | D41 | Good |
| `dxSigned`, `dxPrint`, `dxCorrect` | give it, print it, correct it | D27, D31 | D56 |
| `dxPatients` | find somebody | D25. Search works by name, phone and illness | Good |
| `dxPatient` | know the person | D26, D27, D28 | D58, D61, D62 |
| `dxPatientTrack` | see readings from home | Good | The best page of the app |
| `dxChild`, `dxVaccine` | growth, vaccines | D40, D53 | D59 |
| `dxReports`, `dxDanger`, `dxDangerDone` | act on results | D28, D29. Cannot be put away without an act: right | Strong |
| `dxInbox`, `dxWrite` | answer patients | D29, D42, D43 | Good, `dxWrite` is plain |
| `dxLetters`, `dxLetter` | sick note, fitness, referral | Good | D58, D66 |
| `dxBlock` | say "I am late" | D44. No way to it for home visits | Plain |
| `owDay` and its pages | see the own clinic | D45, D46, D57. The sums add up | Good |
| `dxRound`, `dxStay`, `dxChart` | walk the ward | D34, D35, D54 | Phone good, D62 |
| `dxNext`, `dxDischarge` | home, move, refer, death | D36, D37 | D58, D66 |
| `dxOperations`, `dxOperation` | operate | Consent first, note after: good. D37 | Plain |
| `hvToday`, `hvAsk`, `hvVisit`, `hvMoney` | visit homes | D42, D51 | Strong |
| `lbVerify`, `lbCheck`, `lbCallNow`, `lbSamples` | sign lab reports | D37. Call, read back, then sign: the best flow of the app | D58 |
| `lbScans`, `lbScanReport`, `lbFormF` | report scans | D65. Only the doctor signs Form F: right | D58 |
| `stCall`, `stNotices` | answer a call from the ward | D40 | Strong |
| `stMe`, `stOwn`, `stHelp`, `stWeek` | own things | D47 to D50 | Good, `stWeek` is plain |
| `stSignIn`, `stInvite`, `suHome` | start | First pages good. The 7 steps of a new clinic were only opened | Strong |

## What is good, keep it

- A changed dose must be confirmed, and the page shows the words that the doctor said.
- Amoxicillin for a penicillin allergy and Bactrim for a sulfa allergy are stopped.
- A dangerous result cannot be put away without an act.
- Recording stops when the doctor leaves the visit. A parent agrees for a child.
- No internet: the page says so, with the time of the last update.
- Dark mode, empty pages and error pages are as careful as the rest.

## The 23 earlier points

What was asked in D1 to D23 is in [`AUDIT.md`](AUDIT.md#findings). Each was tried again:

| State today | Which |
|---|---|
| Holds | D3, D4, D5, D8 to D13, D15, D17 to D22 |
| Holds, with a new gap beside it | D6 (D29), D7 (D38) |
| Only partly | D1 and D23 (unknown brands, D30), D2 (after the next patient, D27), D14 (free text, D34), D16 (after death or discharge, D36) |
| Points for all apps | A1 to A5, A7 to A9 and A12 hold here. A6 is not done (D55). A10 is better. A11 is open |

## Order of work

| Step | What | Size |
|---|---|---|
| 1 | Clock (D37), name on the round (D35), "not checked" words (D30, D32), dead ends (D39, D40), Help (D50) | Small |
| 2 | One record for each patient (D24 to D29), then D42, D43, D45 and D55 mostly follow. Write it into the contract before the real server is built | Large |
| 3 | One check wherever a dose is written (D31, D33, D34, D38, D41) | Medium |
| 4 | New objects (D58), growth curves (D59), danger card (D60) | Medium |
| 5 | End of a stay (D36), late or away (D44), print (D56) | Medium |
| 6 | Large letters (D61), computer pages (D62), the rest | Medium |

Steps 1 to 3 come before any doctor tries the app with a real patient.

## For people to decide

- **Aman:** a licensed list of Indian medicines (brands, clashes, highest doses), or only "not checked" in the first version? My advice: "not checked" now, the licensed list before the first paying doctor. Others already warn of clashes: [HealthPlix](https://www.biospectrumindia.com/public/news/98/21699/healthplix-emr-launches-interactive-drug-drug-interaction-feature-.html), [Eka Care](https://eka.care/services/prevent-adverse-drug-reactions-eka-emr-interaction-alert-feature).
- **Clinician ⚕:** highest doses and mg for each kg (D32), what an open potassium blocks (D29), growth curves (D59), which orders end at a death or discharge (D36), the pictures (D58).
- **Lawyer ⚖:** what a prescription must show (D33, D56), correcting a wrong time in a signed record (D37), signing before the registration is checked (D47).

## How this was checked

| Step | Result |
|---|---|
| A robot opened every page in each setting and pressed each button two levels deep. The small clinic shares its pages with the own practice, so only its 8 main ones were opened | 187 openings of 86 different pages, no crash |
| About 60 walks with typing, as a doctor would, mistakes included | The findings above |
| Main pages looked at in light. 20 of them also in dark, in Hindi, on a small phone with 150% letters and at computer width, and pages without data or internet | D58 to D66 |
| The project's own tests for the doctor's pages | 546 pass |
| The real web build in Chromium, on a phone and a computer size | Starts, no errors, keyboard works |
| Contrast, worked out from the colours in the code | D64 |
| Outside sources, opened on 1 Jan 2027 | Linked where used |

**Not checked:** a real phone (Aman has build 8), a real screen reader, a Hindi reader, a real doctor, a clinician, a lawyer, a printer, slow internet, a day with 25 patients, and the full test run of the project. The law's own text on prescriptions was not read. The people in this text are made up.
