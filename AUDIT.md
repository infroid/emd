# Audit of the five apps, screen by screen

_Audit: 29 December 2026. Decisions and new screens: 30 December 2026. Each app was judged as the person who uses it: can they finish their day with these screens alone?_

**Short answer:** with made-up data, all five apps can now finish a normal day. The audit found 99 gaps, and five more came up while building. Each one was decided, on the safe side when in doubt. The server behind the apps is still pretend, so nobody can work with them yet.

| Of 104 findings | How many | Which |
|---|---|---|
| Built | 93 | The last column of each table says what |
| Decided, so that there is nothing to build | 4 | Only clinic visits (A4), one person for each patient app (P1), no platform fee (P6), no ratings (P8) |
| Partly done | 1 | Name of the Grievance Officer (P12) ⚖ |
| Open | 4 | Screen reader in the browser (A10), Hindi reader (A11), where the lab lives (N16), Medicines in the bar (P9) |
| Later | 2 | Ordering a lab test (P7), a visit at home from the patient app (P14) |

| App | Finish a normal day, with sample data? | What still stops a real one |
|---|---|---|
| [Doctor](#1-doctor-app) | Own practice, clinic, hospital, home visits: yes | A clinician has not checked the allergy list, the growth ranges and the vaccines ⚕ |
| [Reception](#2-reception-app) | Clinic, hospital desk, billing, pharmacy: yes | A lawyer has not checked the H1 register, returns and the papers for admission ⚖ |
| [Nurse](#3-nurse-app) | Ward, clinic, homes, lab: yes | Limits for "call the doctor" and the first check are drafts ⚕ |
| [Hospital Owner](#4-hospital-owner-app) | Clinic, hospital, branches: yes | EMD's prices are not decided, nothing is charged |
| [Patient](#5-patient-app) | Own health and clinic visits: yes. A child or a parent without a phone: no | The rule on consent for somebody else ⚖ |

**The rules behind the decisions**

- What a doctor, nurse or pharmacist does by habit stays possible. The app asks before something risky, and it says "not checked" where it did not check.
- Money that goes back, or more than 10% off, needs the owner's yes. Treatment never waits for money.
- Nothing is offered that nobody can deliver yet: no video visit, no lab, no visit at home for patients.
- A page seen by many people shows numbers, never names. Quality reports never show who reported.
- A draft of a medical or legal rule is marked as one, here and in the code.

**Faults that could have hurt somebody** ⚕, all closed in the screens: a sulfa medicine for a sulfa allergy (D23), no allergy check on the ward (D1), a very high BP that reaches nobody (N2), a dangerous result put away without a call (D6), a child without a weight for the dose (D4). The lists and limits behind them are samples until a clinician has read them.

## How to read this

| Mark | Meaning |
|---|---|
| **Now** | What was decided and built since. The other columns stay as the audit found them |
| **Stops** | The person cannot finish the job, or somebody could be harmed |
| **Slows** | It can be done with a workaround, or it costs trust |
| **Later** | Nice to have |
| Phase | Phase of the [plan](https://github.com/infroid/emd/blob/claude/project-thread-qwbkze/docs/PRD.md) that needs it: 1 solo clinic, 2 clinic, 3 hospital and home, 4 chain |
| ⚕ ⚖ | A clinician or a lawyer has to decide. Nothing here is medical or legal advice |
| _known_ | Already listed in [`app/OPEN.md`](https://github.com/infroid/emd/blob/a8ac80015b7b452dd2873ac7970817eb6b0410fa/app/OPEN.md) or planned for a later phase |
| **ran** | Seen by doing the steps in the running app, not only by reading the screen |

**What was looked at:** the newest code, [PR #18](https://github.com/infroid/emd/pull/18) at commit a8ac800. 120 staff and web screens and 98 patient screens, opened 427 times: the patient app and 23 places of work for staff. How, and what was not checked: [at the end](#how-this-was-checked).

---

_The lists "Each screen" say what the audit found on 29 December. What changed since is in the last column of the findings, and the new screens are [here](#new-screens)._

## All apps

| No. | Level | Phase | What the person meets | Complete when | Now |
|---|---|---|---|---|---|
| A1 | **Stops** | 1 | **The clinic's code leads to a web page only.** After signing, the patient scans a code. The patient app has no place to scan or type that code, so its owner does not know how to get the prescription into the app | "I have a code from my clinic" on the first page and in Records | **Built.** `code` scans or takes the code, from the first day and from Records. `codeFound` shows what it brings before it is saved. It opens only for the person on it ⚖ |
| A2 | **Stops** | 1 | **The live queue does not exist.** The token says "Scan to follow the queue. No app needed", and that page was never made. The app shows no token and no "25 minutes late" for a booked visit either | A small queue page: my token, who is inside, about how long. The same on the visit in the app | **Built.** The token's code opens a web page (`pxQueue`), a booked visit opens `queue`. Numbers only, no name |
| A3 | **Stops** | 1 | **"Write to Arjun" opens the patient's own sample chat**, with the patient's own answers to press ("Behtar hai", "Zyada hai"). A doctor cannot write to a patient | A thread on the doctor's side, with the visit it belongs to | **Built.** `dxWrite`: one thread for each patient, and it lands where the patient reads |
| A4 | **Stops** | 2 | **Patients can buy a video, voice or chat visit that no doctor can take.** The Doctor app has no call page and no chat inbox, and does not show that a visit is by video | A call page and a chat inbox for the doctor, or in-person only until then | **Decided: only visits at the clinic in Phase 1.** Video, voice and chat stay in the code behind one switch, off. No page offers them |
| A5 | **Stops** | 1 | **No staff app has a list of notices.** A potassium of 6.2, a yes the owner must give, a doctor called by the ward: each waits until somebody opens the right page. A ward nurse can press "Call the doctor", but no screen shows that call to the doctor | One bell in each app, and a full page for an urgent call with "I am coming" | **Built.** One bell in each staff app (`stNotices`), and a full page for an urgent call (`stCall`) with "I am coming". A locked phone does not ring yet |
| A6 | Slows | 1 | **The made-up people do not agree with themselves.** Sunita has Telmisartan 20 mg in one place and 40 mg in the next, HbA1c 8.1 and 7.4, 68 kg and 71.4 kg. Kavya is 8 in the queue, 29 in the doctor's list and 34 on her bill. Money due is ₹2,200 for the owner and ₹1,700 at the desk. Beds 301 to 324 are "Ward B" for the nurse and "Ward 3" for the manager. Sunday is closed in the hours and open for booking | One list of people, used by every app. Testers stop trusting a screen after one wrong number | **Built.** One list of people, prices, beds and money that all staff apps read |
| A7 | Slows | 1 | **_Me_ has no help, no contact and no own details** in the four staff apps. Nobody can correct their name or phone, or ask how something works | Own details, help and "call EMD" under _Me_ | **Built.** Own details and help under _Me_ (`stOwn`, `stHelp`) |
| A8 | Slows | 1 | **American leftovers.** Albuterol (Salbutamol in India), "such as Acetaminophen" (Paracetamol), "Covered: tiers 1 to 3", "Annual physical", "Bring your insurance card", "ER", Pediatrics, Orthopedics, doctors Marcus Rivera and Leah Cohen, and "India time" beside every hour | Indian names, words and people. The app even offers to switch Albuterol to Salbutamol, which are the same medicine ⚕ | **Built.** Indian names, words, medicines and clinics, in the samples too ⚕ |
| A9 | Slows | 1 | **Words that break the "no SMS" decision:** "They confirm by text" for an emergency contact, "Cloud, SMS and payments" in the privacy notice | The app says how it really reaches them | **Built.** No page speaks of an SMS sent by the app. Sign-up has two steps and no code to the phone, and signing in by email takes a 6-digit code |
| A10 | **Stops** | 1 | **In the browser, typed letters go nowhere once screen-reader mode is on.** The field shows its cursor and stays empty (ran, in Chromium without a screen). A blind helper or doctor could not work | Try it with a real screen reader, then fix or report it to Flutter | **Open.** A fault of Flutter on the web, not of a page. The Android app is not touched by it. Try a real screen reader before the web version goes to staff |
| A11 | Slows | 1 | Hindi is a draft nobody has read. _known_ | A Hindi reader goes through `HINDI.md` | **Open.** Needs a Hindi reader. The new words are drafts as well |
| A12 | Slows | 1 | **Small grey lines under titles, fields and buttons** that repeat the title, tell how the app works or what the next page holds. The owner of EMD read them as clutter | A small line stays only if somebody needs it to act safely | **Built.** The four staff apps lost 73 of them, and 17 are shorter. The patient app lost 149 texts. Folding lines that hid only one or two things are open now, such as "My doctor" under You. What a lawyer or a clinician may want back is in `app/OPEN.md` |

---

## 1. Doctor app

**Who:** Dr. Meera Nair, alone in her clinic, 25 patients a day, 7 minutes each. Later a hospital consultant, a doctor who visits homes, a pathologist, a radiologist.

```mermaid
flowchart LR
  Q[Next patient] --> R[Read the past]:::part --> V[Vitals, examine]:::no --> T[Talk, dictate] --> C[Check each line] --> S[Sign] --> P[Give a print]:::no
  S --> K[Code to scan]
  K --> F[Follow-up, red flag] --> A[Write back]:::no
  classDef no fill:#f7c9c9,stroke:#b22,color:#000
  classDef part fill:#fbe6b8,stroke:#a70,color:#000
```
Red: no screen. Yellow: only a part.

**Good, keep it:** the next patient is always on top. The draft shows the words each line came from. A changed dose must be confirmed before signing. Amoxicillin is refused for a penicillin allergy in the clinic (ran), but see D23. "Clashes between medicines are not checked" is said openly. The fee can be free for a follow-up.

### Findings

| No. | Level | Phase | What the doctor meets | Complete when | Now |
|---|---|---|---|---|---|
| D1 | **Stops** | 3 | **A ward order ignores the allergy** ⚕. Kavita Joshi has "Sulfa allergy" in red. Cotrimoxazole, a sulfa medicine, was ordered and signed without a question (ran). The ward has no check at all | The sulfa and cotrimoxazole case is stopped before signing, and so is each other family in D23 | **Built.** The ward uses the same check as the clinic, before signing |
| D23 | **Stops** | 1 | **The clinic's allergy check knows one family only, penicillin** ⚕. With "Sulfa allergy" on the page, cotrimoxazole got "Name search: no Sulfa" and "Ready for you to sign" (ran). Other allergies are found only when the medicine has the same word in its name, and brand names are not checked. "No Sulfa" reads as "safe". _Partly known_ | A list of allergy families and brands that a clinician has checked. For any other allergy the page says "not checked", never "no" | **Built.** Families, brands and doubles are checked. For anything else the page says "not checked". The list itself is a sample ⚕ |
| D2 | **Stops** | 1 | **A signed prescription is gone.** After signing there is only a code, "Next patient" and "See it as Sunita". No print, no way to open it again, no way to correct a mistake. Many patients want paper, and the plan promises it (FR-25, FR-37, FR-40) | Print on the clinic's letterhead, open from the patient's page, "Correct it" makes a new version | **Built.** `dxSigned`, `dxPrint`, `dxCorrect`. A correction is a new version, the old one stays ⚖ |
| D3 | **Stops** | 1 | **Nowhere to write today's BP, weight, sugar or temperature**, the complaint, or what was found. "Vitals" shows only the last values | A vitals page and two lines: complaint, examination. Both on the print | **Built.** `dxVitals`: only what was measured, complaint and examination, both on the print |
| D4 | **Stops** | 1 | **A child is treated as a small adult.** Kavya is 8. The screen asks whether "Kavya agrees to recording" ⚖. No parent's name, no weight for the dose ⚕, no growth chart, no vaccines, though the desk books "Vaccine" | Parent agrees, weight first, growth and vaccine card | **Built.** A parent agrees, weight first, growth and vaccines (`dxChild`, `dxVaccine`) ⚕ ⚖ |
| D5 | **Stops** | 1 | **The patient's page cannot be used.** Past visits and reports are listed but do not open. No "start visit", call, note or "add allergy" | Every line under "So far" opens. Start, call, write, add | **Built.** Every line opens. Start, call, write, add an allergy |
| D6 | **Stops** | 1 | **Potassium 6.2: only "Seen" and "Tell the patient".** Both make the report disappear (ran). No call, no repeat test, no change of medicine. Reports hide behind a small icon in Patients and are not on Today | Dangerous results on Today, with call, repeat, change | **Built.** On top of Today. Call, repeat, change (`dxDanger`). It goes away only once something was done ⚕ |
| D7 | **Stops** | 1 | **Three promises of Phase 1 have no screen:** setting a target such as fasting sugar under 130 (FR-27), moving or stopping the day 3 question (FR-32), a warning for the same medicine twice (FR-24). A second Metformin went onto the list. The app asked about the new dose, not about the two lines (ran) | One place each in the visit | **Built.** Target, day 3 question and next visit in `dxPlan`. The same medicine twice is asked about |
| D8 | Slows | 1 | Search finds a name only. A phone number and "diabetes" find nobody (ran), though "Diabetes" stands in the row. No "add a patient" | Name, phone, illness | **Built.** Name, phone, illness, and "add a patient" |
| D9 | Slows | 1 | A walk-in is a name and a reason. Then the queue says "Age not recorded". The plan wants three fields | Name, phone, age and sex | **Built.** Name, phone, age and sex, at the desk and in the doctor's own practice, and who is with a child |
| D10 | Slows | 1 | No sick note, fitness certificate or referral letter, though the price list sells "Fitness certificate ₹200" | Three letters, filled in, printed with the prescription | **Built.** Sick note, fitness, referral (`dxLetters`). None can be dated back ⚖ |
| D11 | Slows | 1 | No day off, no blocked hour, no "I am late" for a doctor without a helper | Block time from Today, patients are told | **Built.** `dxBlock`: late, an hour, a day. The desk and the patients see it |
| D12 | Slows | 1 | The _Clinic_ page of a solo doctor is somebody else's: three doctors, a pharmacy, a billing clerk, "the doctor was away" | Her own clinic, one doctor and one helper | **Built.** Own practice has its own numbers, prices and helper |
| D13 | Slows | 2 | No favourites or templates. _known, FR-28._ [Eka Care](https://www.eka.care/eka-for-doctors/emr-ehr-medical-software) and [Practo Ray](https://www.practo.com/ray) both have them | A usual prescription in three presses | **Built.** Usual prescriptions, kept by the doctor. Doses are confirmed each time ⚕ |
| D14 | **Stops** | 3 | **An order in a bed cannot be stopped, held or changed.** The rows do not open. A new order is two free lines, "what" and "how often": no strength, way or end | Orders like the clinic's medicines, with stop and hold | **Built.** Strength, way, how often, end. Hold, stop and change with a reason |
| D15 | **Stops** | 3 | **The round is blind.** For a bed: four vitals and the orders. No lab results, scans, medicine chart, fluid balance or nurse's notes. "Seen today" saves no note | Results, chart and one line of note for each day | **Built.** `dxChart`: results, medicines given, fluids, notes. One line of note for each day |
| D16 | **Stops** | 3 | **Cannot admit, send home, move or refer.** "Send home" shows only where the sample already says so. No request to admit from the visit, no second opinion, no "left against advice", no death summary | These five on the patient's page. [NABH](https://portal.nabh.co/) asks for the discharge ones | **Built.** `dxNext`: admit, ask another doctor, move, against advice, death ⚕ ⚖ |
| D17 | **Stops** | 3 | **A surgeon has no theatre.** No list of own operations, no booking, no operation note, no consent taken | My operations, note after the operation | **Built.** `dxOperations`, `dxOperation`: own list, signed by the patient, note afterwards ⚕ ⚖ |
| D18 | Slows | 3 | In the hospital, _Today_ is the queue of Dr. Nair's own clinic. No "on call tonight" | The hospital's outpatients, and who is on call | **Built.** The hospital's outpatients, and who is on call tonight |
| D19 | Slows | 3 | A doctor who visits homes takes the fee at the end (good) but has no page for what was earned or is still owed. A nurse has one | The nurse's _Earned_ page | **Built.** The same _Earned_ page as the nurse |
| D20 | Slows | 3 | Lab: a report cannot get a comment, and cannot be corrected after signing | Comment, corrected report with both versions | **Built.** Comment, and a corrected report with both versions ⚖ |
| D21 | **Stops** | 3 | Scans: **a missing doctor's signature on a Form F is closed with one press by anyone: "It is signed"** ⚖. The form has no father's or husband's name, address, children or registration number, which the [official form](https://pndt.mohfw.gov.in/WriteReadData/mainlinkfile/File55.pdf) asks for (the version now in force was not checked) | Only the doctor signs. All fields of the current form | **Built.** Only the doctor signs. All fields of the form that could be found ⚖ |
| D22 | Slows | 3 | Scans: the report is made for a chest X-ray only. An ultrasound of the belly gets the same lines. No picture, no "tell the doctor now" | Lines for each kind of scan, urgent finding as in the lab | **Built.** Lines for each kind of scan, and "tell the doctor now" ⚕ |

### Each screen

| Screen | The doctor comes to | Result |
|---|---|---|
| `dxToday` | see who is next and what is urgent | Good. Add dangerous results (D6), walk-in fields (D9), block time (D11) |
| `dxConsult` | talk, look, write | Good for talking. Vitals, examination (D3), child (D4), targets (D7) |
| `dxRx` | check, change, sign | Clear, but the allergy check is thin (D23). No print or second look (D2), no letters (D10) |
| `dxPatients` | find a patient | Name only (D8) |
| `dxPatient` | know the person | Read only, nothing opens (D5) |
| `dxPatientTrack` | see readings from home | Complete. "Not checked" is said clearly |
| `dxReports` | act on results | Cannot act (D6) |
| `dxInbox` | answer red flags and refills | Good: call, offer a visit, Done with undo. Writing is broken (A3) |
| `owDay` _Clinic_ | see her own clinic | Another clinic's numbers (D12) |
| `owClinic` and its pages | change hours, fee, prices | See [Owner](#4-hospital-owner-app) |
| `dxRound` | walk the ward in order | Good order, the sickest first. No way to add a patient (D16) |
| `dxStay` | decide for one bed | Blind and unsafe for allergies (D1, D14, D15) |
| `dxDischarge` | send home with a good summary | Good: asks for what is missing. Medicines and test results cannot be opened there, no print |
| `lbVerify`, `lbCheck` | sign lab reports | Good: last value beside the new one, call first. Comment (D20) |
| `lbCallNow` | reach the ward doctor | Complete: read-back before "The doctor knows" |
| `lbScans`, `lbScanReport` | do and report scans | One kind of report (D22) |
| `lbFormF` | keep the pregnancy scan register | A signature anyone can press (D21) |

---

## 2. Reception app

**Who:** Ramesh, helper in a small clinic. Sana at a clinic desk with three doctors. In a hospital also admission, billing and the pharmacist.

```mermaid
flowchart LR
  C[Phone rings] --> B[Book]:::part --> L[Remind, call list] --> W[Arrives, walk-in]:::part --> T[Token] --> F[Fee] --> R[Receipt]:::no --> E[Day end]
  X[Asks: my last visit?] --> S[Find the patient]:::no
  classDef no fill:#f7c9c9,stroke:#b22,color:#000
  classDef part fill:#fbe6b8,stroke:#a70,color:#000
```

**Good, keep it:** one queue for each room, call the next token, "Unwell now" in one press, late message to everyone waiting, a PIN for each person on a shared computer, cash counted before it is accepted, token numbers only on the TV. The computer layout of the queue is strong.

### Findings

| No. | Level | Phase | What the receptionist meets | Complete when | Now |
|---|---|---|---|---|---|
| R1 | **Stops** | 1 | **A patient cannot be found.** There is no search by name, phone or token. A good patient page exists (`fdPerson`: number, visits, book, copy of the record), but no button leads to it | Search on top of the queue, every name opens that page | **Built.** `fdFind` on top of the queue: name, phone or token. Each search is in the log |
| R2 | **Stops** | 1 | **A booking forgets the phone number.** The sheet asks for it, only the name is saved, and it books with no number at all. So nobody can be called back, and the call list (FR-38) stays empty | Number needed and saved. A slip or a code for the patient | **Built.** No booking without a number. A slip with a code (`fdBooked`) |
| R3 | **Stops** | 1 | **Only six days can be booked.** Doctors say "come in 14 days" and "in 3 months" | A calendar | **Built.** A calendar, months ahead |
| R4 | Slows | 1 | A new person is a phone number and a name. No age, sex or parent, so the doctor starts with "Age not recorded" | Age and sex, parent for a child | **Built.** Age and sex, a parent for a child |
| R5 | Slows | 1 | The day 3 call asks "How are you?", but the answer can only be "Talked" or "No answer". The doctor never hears "worse" | Better, same, worse. Worse goes to the doctor | **Built.** Better, same, worse. "Worse" goes to the doctor at once |
| R6 | Slows | 1 | No receipt after the fee. The clinic desk has no card, part payment, discount or refund, the hospital's bill has all four | Receipt, and the same ways to pay | **Built.** Receipt, card, part payment, discount, refund. A refund and more than 10% off need the owner's yes |
| R7 | Slows | 1 | "Cancel visit" in Bookings cancels at once, without a question or "the patient is told". The queue does this right | Same as in the queue | **Built.** Asks first, and says that the patient is told |
| R8 | Slows | 1 | The same person stands twice on one day (Meena Joshi 5:00 PM and 7:30 PM). The plan allows one open booking for each number | The app says "already booked" | **Built.** One open booking for each person |
| R9 | **Stops** | 3 | **Only one made-up patient can be admitted.** No list of who waits for a bed, no emergency, no one who comes without the doctor's request. No relative, ID, policy number, deposit or police case ⚖ | A list, a short form, an emergency way in | **Built.** Who waits for a bed, an emergency way in, papers later (`fdAdmitForm`) ⚖ |
| R10 | **Stops** | 3 | **Money of a stay is half there.** The desk can ask the family for an advance, but not take it or see it. No bill so far to print, no final bill, no change of bed. Head office has a rule "Advance for a bed ₹10,000" that no screen uses | Take advance, print so far, final bill, move bed | **Built.** Advance, bill so far, final bill, move. Treatment never waits for the advance ⚖ |
| R11 | Slows | 2 | A bill cannot be started, and no line can be added or removed | New bill, add a line from the price list | **Built.** `blNew`, and lines from the one price list |
| R12 | Slows | 3 | "Where is my father?" No place to look up who lies where, no visitor pass, no estimate before an operation | Look up by name, pass, estimate | **Built.** Look up, visitor pass, printed estimate ⚖ |
| R13 | Slows | 3 | Home visits: the board hands visits out, but a new one cannot be written down when somebody calls | "Add a visit" | **Built.** `hvNew` |
| R14 | **Stops** | 2 | Pharmacy: **a gap in the H1 register cannot be filled.** "Address missing" does not open ⚖ | Press the line, add the address, keep who did it | **Built.** The line opens, the address goes in, who did it stays ⚖ |
| R15 | Slows | 2 | Pharmacy: no sale of simple things without a prescription, no return, no paper prescription from outside. No price or batch while giving. Tramadol, alprazolam and zolpidem stand in the same list as antibiotics ⚖ | Counter sale, return, price and batch in view | **Built.** `pmSale`, `pmPaper`, returns, price and batch in view. Controlled medicines stand apart ⚖ |
| R16 | Slows | 1 | Day end: nothing for "paid the tea and the courier" until the cash is short, no handover between two shifts | Small expenses, handover | **Built.** Small expenses, and the drawer handed over with a count |
| R17 | Later | 2 | On a computer, bills are a narrow phone column. No search across the app, no keyboard way | A table with the bill beside it | **Built.** Bills beside the open bill. No keys of the keyboard yet |

### Each screen

| Screen | The receptionist comes to | Result |
|---|---|---|
| `fdToday` | run the queue | Good, strongest screen of the app. Search is missing (R1) |
| `fdWalkIn` | take in somebody new | Quick: phone, reason, doctor, token. Age and sex (R4) |
| `fdToken` | give a number | Good. Its code leads nowhere (A2) |
| `fdFee` | take the fee | UPI and cash only, no receipt (R6) |
| `fdPerson` | help a known patient | **Nobody can reach it** (R1) |
| `fdWeek` | book, move, cancel | Six days, no phone number (R2, R3, R7, R8) |
| `fdCalls` | call back | Answers are lost (R5) |
| `fdLate` | tell people the doctor is late | Complete at the desk. The patient sees it nowhere (A2) |
| `fdTv` | show who is next | Complete: large, no names, Hindi and English |
| `fdClose` | hand in the cash | Good: asks why the cash differs. Expenses, handover (R16) |
| `fdMore` | find the rest | Complete |
| `hvBoard` | plan home visits | Cannot add one (R13) |
| `fdAdmit` | give a bed | One sample patient (R9) |
| `blStays`, `blStay` | watch the cost of a stay | Good warning before the cover ends. No money in, no final bill (R10) |
| `blBills`, `blBill` | bill and take money | Good: a refund and a discount of 20% need a second yes. No new bill (R11) |
| `blClaims`, `blClaim` | get claims paid | Good: "we act" and "they act" apart, papers as a list. The insurer has [1 hour to approve and 3 hours at discharge](https://taxguru.in/corporate-law/master-circular-irdai-insurance-productsregulations-2024health-insurance.html), the clock fits that |
| `blDay` | close the billing day | Complete: finds a UPI payment that belongs to no bill |
| `pmQueue`, `pmDispense` | give medicines | Good: scan each strip, partial, brand needs a yes. No counter sale (R15) |
| `pmRefills` | give the next month | Complete: stops when the prescription is used up |
| `pmStock`, `pmItem`, `pmCount` | keep the shelf right | Good. "Order" is only a list, taking goods in belongs to the store |
| `pmRegister` | keep the H1 book | Gaps stay open (R14) |
| `pmWard` | send to the wards | Complete |
| `stSignIn`, `stCode`, `stInvite`, `stWhich`, `stPin`, `stMe`, `stApps` | get in, lock, switch | Complete, for all staff apps. Help and own details (A7). `stApps` is for samples only |

---

## 3. Nurse app

**Who:** Reshma on a ward with six beds. A nurse in a clinic. A private nurse and a home-care nurse. A lab technician.

```mermaid
flowchart LR
  T[Take over] --> N[New patient comes]:::no --> V[Vitals] --> M[Medicines] --> O[Do the orders]:::part --> W[Write down what happened]:::no --> H[Hand over]
  V -- off --> D[Doctor called]
  classDef no fill:#f7c9c9,stroke:#b22,color:#000
  classDef part fill:#fbe6b8,stroke:#a70,color:#000
```

**Good, keep it:** two scans before "Given". A reason when a dose is not given. On the ward, a low oxygen turns the button into "Save and call the doctor" and shows who answers (ran). The three stops in theatre are read aloud. "Not safe" at a home has 112 first. An injection at home needs a doctor's order.

### Findings

| No. | Level | Phase | What the nurse meets | Complete when | Now |
|---|---|---|---|---|---|
| N1 | **Stops** | 2 | **The clinic nurse cannot type what she is asked for.** The queue says "Weight, height" and "BP, sugar". The page has oxygen, pulse, breaths, temperature and BP only | The fields follow the request | **Built.** The fields follow the request |
| N2 | **Stops** | 2 | **BP 182 over 120 reaches nobody** ⚕. In the clinic it is saved and the next patient comes up (ran). The ward calls the doctor for the same number | "Tell the doctor now", and the patient moves up | **Built.** `nuHigh`: measure again, tell the doctor now, the patient moves up ⚕ |
| N3 | **Stops** | 3 | **No first assessment when a patient comes to a bed** ⚕. No allergies asked, no pain, fall risk, pressure sores or belongings. NABH asks for a first assessment, again at set times, with an early-warning score | One page on arrival, a short one each shift | **Built.** `nuFirst`: allergies, pain, falls, skin, belongings. No score, that needs a clinician ⚕ |
| N4 | **Stops** | 3 | **"Fluid chart, 2:00 PM" is a tick, not a chart.** No intake, urine, drip rate or balance | A chart with today's sum | **Built.** In, out, drips and the sum of the day in `nuChart` |
| N5 | **Stops** | 3 | **The nurse does not see the doctor's orders**, results or notes. "Sputum sample" comes from nowhere. An order by phone cannot be written down | Orders with who and when, order by phone read back and signed later ⚖ | **Built.** Orders with who and when, and an order by phone that is read back and signed later ⚖ |
| N6 | **Stops** | 3 | **Nobody can come, move or leave.** "New at 3:30 PM" and a free bed do nothing. The nurse cannot take a patient in, move one or say "has left" | Take in, move, has left | **Built.** Take in, move, has left |
| N7 | Slows | 3 | After oxygen 84 was saved, the ward list still says "Oxygen 91%" (ran). The next nurse reads the old number | The list shows the last value and its time | **Built.** The last value and its time |
| N8 | Slows | 3 | No "only when needed" medicines, no drip that runs. "Hold" and "Refused" open the same five reasons, without a free line | As needed, drips, own reason | **Built.** As needed, running drips, own reason ⚕ |
| N9 | Slows | 3 | Handover: "Rita takes over" is one press by the person who leaves. Rita confirms nothing | Rita reads and accepts, bed by bed | **Built.** `nuAccept`: the next nurse reads and accepts, bed by bed |
| N10 | **Stops** | 3 | No report of a fall, a wrong medicine or a needle injury | "Something went wrong" on the bed and in _Me_ | **Built.** `stWrong`, from the bed and from _Me_. Quality sees what, never who |
| N11 | Slows | 3 | Own duty: _Me_ says "Until 2:00 PM" and nothing more. No week, no swap, no leave. The manager asks three nurses to come tonight, but the nurse has no screen to say yes | My week, and the question with yes and no | **Built.** `stWeek`: own week, swap, leave, and yes or no when asked to come |
| N12 | Slows | 2 | Clinic nurse: "Items used" belongs to the job, but nothing leads to it. No list of dressings, injections and vaccines to do | Both from the queue | **Built.** `nuTodo`, `nuJob`, and what was used |
| N13 | **Stops** | 3 | At home: **the dressing has only "Done" and "Leave it out".** No note, no picture. The page shows "Last visit: wound smaller, dry and clean", but nobody can write that line | A note and a picture, for the next visit and the doctor | **Built.** Note and picture of a wound, seen at the next visit ⚕ ⚖ |
| N14 | Slows | 3 | Private nurse: no list of own patients, no old visits, and a patient who rings up directly cannot be added. _Earned_ can remind, but cannot mark a debt as paid | My patients, add one, "they paid" | **Built.** `hvPeople`, add one, "they paid" |
| N15 | Slows | 3 | Lab: a haemoglobin of 4.1 was typed and passed the first check without a question (ran) ⚕. The control of a machine can only pass. A person who walks in cannot be registered | "Type it again", failed control stops the machine, add a person | **Built.** Typed twice, a failed control stops the machine, "Add a person" ⚕ |
| N16 | Later | 3 | A lab technician looks for a lab app, not a nurse's. Moving the job is one line of code | Ask two technicians | **Open.** Ask two technicians. One line of code moves it |

### Each screen

| Screen | The nurse comes to | Result |
|---|---|---|
| `nuWard` | see her six beds | Good. Old values (N7), free beds do nothing (N6) |
| `nuBed` | look after one person | Vitals, doses, to do, call. No orders, results or notes (N3, N4, N5) |
| `nuGive` | give a dose | Good and safe. As needed, drips (N8) |
| `nuRound` | do the 1 PM round | Complete for tablets |
| `nuVitals` | write vitals | Good on the ward. Wrong fields and no alarm in the clinic (N1, N2) |
| `nuUse` | write what was used | Complete on the ward and at home. Not reachable in the clinic (N12) |
| `nuAsk` | get supplies | Complete. A clinic sees the same list as a ward |
| `nuTheatre`, `nuStops` | make ready and be safe | Complete ⚕ |
| `nuHandover` | hand over | Good list. One-sided (N9) |
| `nuQueue` | vitals before the doctor | Order is good, the page behind it is not (N1, N2) |
| `hvToday` | see today's homes | Complete |
| `hvVisit` | do one visit | Good: way, call, tasks, fee. No note (N13) |
| `hvAsk`, `hvArea` | choose work | Complete: no name or address before the yes. Fee in steps of ₹50 |
| `hvMoney` | see what was earned | Cannot mark as paid (N14) |
| `lbSamples`, `lbSample`, `lbEnter` | run the lab | Good trail of each tube. No question on a dangerous value (N15) |
| `lbRound`, `lbCollect` | take blood | Complete: person first, then each tube, reason if not |
| `lbMachines` | trust the machines | Control can only pass (N15) |

---

## 4. Hospital Owner app

**Who:** Dr. Kulkarni owns a clinic with three doctors. The owner of an 80-bed hospital. A hospital manager, a store keeper, the head office of a chain.

```mermaid
flowchart LR
  G[Glance at the day] --> W[Why is it low?]:::no --> P[Which doctor, which month]:::no
  G --> Y[Yes or no] --> H[What did I decide?]:::no
  M[Month end] --> X[Expenses, doctor's share, tax]:::no
  classDef no fill:#f7c9c9,stroke:#b22,color:#000
```

**Good, keep it:** the day in one look, every yes shows who asks and why, a log that nobody can change, rights for each job on one page, EMD's own people need a yes to look, counts instead of names, "a word that is not allowed" on the web page.

### Findings

| No. | Level | Phase | What the owner meets | Complete when | Now |
|---|---|---|---|---|---|
| O1 | **Stops** | 2 | **Nothing is behind a number.** Taken today, still due, missed and the week do not open. No yesterday, no month, no other date | Press a number, see the list. Day, week, month | **Built.** Taken, due, visits and missed open. Day, week, month (`owTaken`, `owDue`) |
| O2 | **Stops** | 1 | **"Pay by" and "Take all your data" end in "Not part of this sample".** Both are needed before the first clinic can pay, and before it dares to start (FR-44) | A pay page and an export | **Built.** `owPay` and `owExport`. The export needs the passkey and is gone after 7 days. Nothing is charged yet |
| O3 | Slows | 2 | No expenses, no profit, no share for a visiting doctor, nothing for the accountant | Month page: in, out, each doctor, file for the accountant ⚖ | **Built.** `owMonth`: in, out, each doctor's share, a file for the accountant ⚖ |
| O4 | Slows | 1 | A price moves by ₹10 for each press, so ₹500 to ₹800 is 30 presses. Nothing can be added or removed. The first fee is ₹400 in the set-up and ₹500 here | Type the price, add and remove a line, one source | **Built.** Typed, added, taken off. One list for desk, bills and web page |
| O5 | Slows | 2 | A decision is gone after yes or no. "Looked up 31 people, worth a look" cannot be looked at. No date, no person, no file | "Decided" list, lines that open, filter | **Built.** `owDecided`, and a log whose lines open, by kind |
| O6 | Slows | 2 | A person in _People_ is a passkey and "Remove". No phone, hours, leave, attendance or change of job | These five | **Built.** Phone, hours, leave, days worked, change of job |
| O7 | **Stops** | 3 | **The hospital's day is a clinic's day:** ₹14,700 and 22 seen, for 80 beds. The billing desk shows ₹69,950 for the same day. No money from stays, claims or theatre, no departments | Outpatients, stays, pharmacy, lab. Claims still owed | **Built.** Outpatients, stays, pharmacy, lab, and claims still owed |
| O8 | **Stops** | 3 | **Only 24 of 80 beds can be seen.** No other ward, no ICU. A patient cannot be moved. The owner sees "A patient needs a bed", opens it, and can do nothing | All wards, move, give a bed | **Built.** All 80 beds by ward, give one, move somebody |
| O9 | **Stops** | 3 | **Nobody in any app can add, move or cancel an operation.** Theatre is a list to read and print. [MocDoc](https://mocdoc.com/hospital-management-system) names operation scheduling | Add, move, who operates, which room | **Built.** Add, move, cancel, who operates, which room. A clash is refused |
| O10 | **Stops** | 3 | **Duty is three shifts of today.** No week, no leave, and no names of who is here | A week to fill, names, leave | **Built.** `mgWeek`: names, leave. Less than 11 hours of rest is asked about ⚖ |
| O11 | Slows | 3 | The hospital's price list is the clinic's: ECG, dressing, nebuliser. No bed, theatre, package or insurer's rates | Prices of a hospital | **Built.** Beds, theatre, packages and an insurer's rate |
| O12 | Slows | 3 | Nothing about quality: falls, infections, complaints, patients who came back. No list of licences with their end dates (registration, fire, waste, scan room, pharmacy) ⚖ | One page each. NABH looks for both | **Built.** `mgQuality` counts, without who reported. `mgLicences` reminds 90 days before ⚖ |
| O13 | Slows | 3 | Store: goods come in without batch and end date, though "Expired" is a reason to throw away. No new item or supplier | Batch and date at the door, add an item | **Built.** Batch and end date at the door, a new item, a new supplier |
| O14 | Slows | 3 | Machines and waste keep no past. A new machine cannot be added | History, add | **Built.** Past work, and "Add a machine" |
| O15 | Slows | 4 | Head office sees visits and "collects 75%", but no rupees, no beds and no people across branches. "New branch" follows one branch and cannot start another | Money and beds for each branch, start one | **Built.** Money and beds for each branch, and starting one |
| O16 | Slows | 1 | Set-up: four medical councils to choose from, no degree or speciality, fee only in steps of ₹50. "Add them one by one" opens the queue of the day, there is no form | All state councils, degree, type the fee | **Built.** All state councils, degree, the fee typed, a form for one patient (`suPatient`) |

### Each screen

| Screen | The owner comes to | Result |
|---|---|---|
| `owDay` | know the day | Good glance, no way deeper (O1). Wrong for a hospital (O7) |
| `owApprove` | say yes or no | Good. No history (O5) |
| `owStaff`, `owPerson` | manage people | Invite is good. A person is thin (O6) |
| `owRole` | decide who may do what | Complete |
| `owClinic`, `owHouse` | find a department | Complete |
| `owPrices` | set prices | Steps of ₹10, fixed list (O4, O11) |
| `owSite` | keep the web page right | Good check of words. Text cannot be written here, "See the page" shows nothing |
| `owLog` | see who did what | Good. Cannot be searched (O5) |
| `owPlan` | pay EMD, leave EMD | Clear price. Both buttons end (O2) |
| `suHome`, `suYou`, `suClinic`, `suCheck` | open a clinic in a day | Good: 4 of 7 steps are enough. Councils, degree (O16) |
| `suHours`, `suFee`, `suPoster`, `suHelper`, `suImport` | set the clinic up | Good. No holidays in the hours. Steps, one by one (O16) |
| `mgHome` | see what is stuck | Good, the best page for a manager |
| `mgBeds` | find a bed | One ward (O8) |
| `mgLeaving` | get people home | Complete: who holds it up, remind |
| `mgTheatre` | run the theatre | Read only (O9) |
| `mgDuty` | fill the shifts | Today only (O10) |
| `mgMachines`, `mgWaste` | keep the house safe | Good for today (O14) |
| `skStock`, `skItem`, `skBuy`, `skOrders`, `skOrder`, `skAsks` | keep the store | Good: days left, a bill that does not match is held back |
| `skReceive` | take goods in | No batch or date (O13) |
| `chBoard`, `chBranch`, `chNew` | watch the branches | Thin (O15) |
| `chRules`, `chItems`, `chMove` | keep branches alike | Good: locked, usual, open. A wrong "Yes, the same" cannot be undone |

---

## 5. Patient app

**Who:** Aarav, 35, diabetes and asthma. Sunita, 52, uses the web page behind the code. Priya, looks after a child and a parent.

```mermaid
flowchart LR
  A[Doctor signs] --> B[Prescription in my app]:::part --> C[Doses] --> D[Readings] --> E[Next visit]
  E --> F[At the clinic: my number]:::no
  G[My child, my mother]:::no --> C
  E --> H[Blood test at home]:::no
  classDef no fill:#f7c9c9,stroke:#b22,color:#000
  classDef part fill:#fbe6b8,stroke:#a70,color:#000
```

**Good, keep it:** one press for a dose, "not marked" instead of "missed", a question when a reading looks wrong, consent that says who, why and until when, "Who looked", SOS that never claims help is coming, "pay at the clinic", a calm first day with two things to do, delete and export without tricks. This is the most complete of the five apps.

### Findings

| No. | Level | Phase | What the patient meets | Complete when | Now |
|---|---|---|---|---|---|
| P1 | **Stops** | 2 | **Priya has no way in.** A booking is always for the account holder, nobody asks "Who is it for?". A child appears only under ABHA. There is no switch between people. _Child's records are planned as FR-43, a parent without a phone is not_ ⚖ | "Who is it for?" when booking, and one place for each person | **Decided by Aman: the app is about its user only.** Nobody is asked "Who is it for?". Others live under _Family_. A child or a parent without a phone waits for the rule on consent ⚖ |
| P2 | **Stops** | 1 | **"Doctor's notes" are empty.** The page has a title, a date and "Signed". The text opens only as an outside file. This is what patients come for. A past visit does show a short summary | The note on the page, in plain words | **Built.** What to do, what the doctor wrote, when to go to a hospital. The signed paper stays below ⚕ |
| P3 | Slows | 1 | A visit at the clinic has no address, no phone number of the clinic, no token and no wait. It says "Come 10 min early" and "Bring your insurance card" | Address, call, my number, about how long | **Built.** Address, way, call, number, when to come, what to bring, and the queue on the day |
| P4 | Slows | 1 | A booking never asks why. The doctor sees a name without a reason | One line, may stay empty | **Built.** "What is it about?" May stay empty |
| P5 | Slows | 1 | The list of doctors shows name, time and fee. No clinic, distance or language, no city to choose, though "Nearest" can be picked | These three in the row, a city on top | **Built.** Clinic, distance and language in the row, own city first, others one tap away. The list of everybody shows less |
| P6 | Slows | 1 | **A fee of ₹49 "Platform, with GST" shows up only when paying**. Insurance takes ₹100 off in the same list, so the total is below the doctor's fee and nobody notices. The plan says the app is free ⚖ | No fee, or say it before the time is picked | **Decided: no fee.** The patient pays what the clinic asks, nothing on top |
| P7 | Slows | 3 | "HbA1c is due" leads to doctors, not to a test. No lab, no sample taken at home. [Apollo 24/7](https://apps.apple.com/in/app/apollo-247-health-medicine/id1496740273) offers it | Order the test the doctor wrote, or show labs near | **Later.** Needs labs that take part. Until then the doctor's test stands in the note and the plan |
| P8 | Slows | 1 | Doctors have ratings (4.9, 412 people) and "Top rated". The clinic's own web page forbids it: "No stars, no praise" ⚖ | One rule. Registration, years and languages instead | **Decided: no ratings, no praise.** Registration, years and languages. Pharmacies have none either |
| P9 | Slows | 1 | _Medicines_ is not in the bottom bar. It is behind the ring on Home, behind Records or in Search | Ask in the app test whether people find it | **Open.** The app test asks whether people find it |
| P10 | Slows | 2 | Insurance: no Ayushman Bharat (PM-JAY) card, though the hospital's billing has it | PM-JAY beside private insurance | **Built.** PM-JAY beside private insurance |
| P11 | Slows | 1 | Emergency contacts can only be husband or wife, parent, brother or sister, child. A neighbour or friend often lives nearer | Friend, neighbour, other | **Built.** Friend, neighbour, doctor |
| P12 | Slows | 1 | Help topics give no answer, and the Grievance Officer is "To be added". _known_ | Answers, and a name ⚖ | **Part.** Each topic leads to its answer. The officer's name is open ⚖ |
| P13 | Slows | 1 | "Laws and rules" lists GDPR, HIPAA and SOC 2. It says "not a certificate", yet it reads like a claim ⚖. In Terms, "Read the full terms" does nothing | Indian rules that apply. The terms open | **Built.** Only Indian laws, and the full terms open ⚖ |
| P14 | Slows | 3 | No visit at home can be asked for, though doctor and nurse apps wait for such requests. _known_ | A kind of visit, "At my home" | **Later.** With Phase 3, when somebody can take such a visit |
| P15 | Slows | 2 | An order of medicines cannot be cancelled or returned. A carer cannot book or order. _known_ | As decided in `OPEN.md` | **Built, and decided.** An order can be cancelled until it leaves the pharmacy. Medicines handed over do not come back ⚖. A carer does not book or order |
| P16 | Later | 1 | "Main doctor, for referrals" is an American idea. In India nobody needs a referral | "My doctor" | **Built.** "My doctor" |
| P17 | **Stops** | 1 | _Found while building._ Privacy and Linked records said "That did not work" to everybody without a linked ABHA | No fault where there is none | **Built** |
| P18 | Slows | 1 | _Found while building._ Home, news, dose sheets and the ABHA page showed other people | Only the user | **Built** |
| P19 | Later | 1 | _Found while building._ The open SOS tab lay in a dent of the wrong shape | A round one | **Built** |
| P20 | **Stops** | 1 | _Found while building._ Sign-up sends no SMS any more, so a phone number is not proven. Whoever got hold of an invitation could type the invited number and see somebody's medicines | Nothing shows before the sender knows who it is | **Built.** The sender sees the name and email of who accepted, can call the person they asked, and says "Yes, it is Raj" or "No, stop it". Until then the other side sees nothing |

### Each screen

| Screens | The patient comes to | Result |
|---|---|---|
| `splash`, `confirm`, `language` | start | Complete. A code from the clinic has no place (A1) |
| `home`, `notifications`, `search`, `activity` | see what matters now | Complete. One thing first, the rest small |
| `rx`, `rxDetail`, `rxNew` | take medicines right | Complete ⚕. Names (A8), place in the bar (P9) |
| `reminders` | be reminded | Complete on screen, nothing rings yet _known_ |
| `ehr`, `recGroup`, `catDetail`, `upload` | find a paper | Good. A photo is checked before it is saved |
| `labDetail` | understand a result | Complete: the lab's own range, "needs a look" instead of a verdict |
| `recordDetail` | read what the doctor wrote | Empty (P2) |
| `share` | show a doctor one thing | Complete: who, what, until when |
| `anatomy`, `organ` | see records by body part | Complete. No score |
| `doctors`, `specialties`, `specialtyDocs`, `docResults` | find a doctor | Rows say too little (P5), stars (P8) |
| `docProfile`, `pcpPicker` | trust a doctor | Good: registration and when it was checked (P8, P16) |
| `chat` | ask the doctor | Good here, nobody on the other side (A3, A4) |
| `booking`, `payment`, `bookingDone` | book | Clear and with refund rules. For whom, why, fee (P1, P4, P6) |
| `appointments`, `apptDetail` | get ready for a visit | Good for video. Thin for a clinic visit (P3) |
| `video` | see the doctor | Good test of camera and sound. No doctor can join (A4) |
| `pharmacy`, `refillCart`, `pharmacyPick`, `pharmacyCheckout` | get medicines | Complete: price first, pharmacist checks (P15) |
| `orders`, `orderDone`, `orderTrack` | know where it is | Complete (P15) |
| `insurance`, `claims` | use the insurance | Good. Tiers (A8), PM-JAY (P10) |
| `track`, `trackTopic`, `measure`, `trackPlan`, `weekly`, `todo` | follow their health | Complete ⚕. No target means no colour |
| `sources`, `doctorView`, `brief`, `briefAsk` | save effort | Complete |
| `research`, `researchDetail` | learn | Asks first, then one short read a day from real papers. Each page says "Not checked by a doctor" ⚕ ⚖ |
| `sos`, `sosPending`, `sosActive`, `incidents`, `incidentDetail` | get help | Complete ⚕ ⚖. "Call 112" always on top |
| `contacts`, `addContact`, `medical`, `editMedical` | be ready for an emergency | Relations (P11), "by text" (A9) |
| `family`, `inviteCarer`, `carer`, `caredPerson`, `careInvite` | look after each other | Complete for two people with phones, see P20. Not for a child or a parent without one (P1) |
| `familyMember`, `sharedRecords`, `emergencyAuth` | see what was shared | Complete |
| `abhaHub`, `abhaCreate`, `abhaCard`, `abhaProfile`, `abhaScan` | have and use an ABHA | Complete, with Hindi on each page. Best at a counter: scan and get a token |
| `abhaRecords`, `abhaFacilities`, `abhaDependents`, `abhaEmergency` | join up records | Complete. A child ends here (P1) |
| `abhaConsent`, `abhaConsentReq`, `abhaConsentDetail`, `consentArtefact` | decide who sees what | Complete |
| `privacy`, `accessLog`, `aiAccess`, `dataRights` | stay in charge | Complete |
| `privacyNotice`, `compliance`, `grievance` | know the rules | Terms do not open, foreign laws (P12, P13) |
| `profile`, `account`, `notifPrefs`, `onPhone` | change settings | Complete |
| `helpCenter`, `supportChat` | get help | No answers yet (P12) |
| `dietSheet` | send a diet to MyFoodCraving | Complete. The other app was not looked at |
| Web pages `pxBook`, `pxCode`, `pxVisit`, `pxCheckin`, `pxConsent`, `pxChat` | manage without the app | Good for Sunita: tablets, reminders, day 3. Booking shows three times and no address. A visit can only be changed by a phone call. `pxChat` is a sample |

---

## New screens

Built on 30 December 2026, in both languages, light and dark, for phones and computers. A missing field or button is in the tables above.

| App | New screens |
|---|---|
| All staff apps | Notices `stNotices`, `stNoticesSet` · Urgent call `stCall` · My week `stWeek` · Something went wrong `stWrong` · Own details `stOwn` · Help `stHelp` |
| Doctor | Today's vitals `dxVitals` · Signed, print, correct `dxSigned`, `dxPrint`, `dxCorrect` · Target and follow-up `dxPlan` · Child and vaccines `dxChild`, `dxVaccine` · Dangerous result `dxDanger`, `dxDangerDone` · Letters `dxLetters`, `dxLetter` · Write to a patient `dxWrite` · Block time `dxBlock` · In the hospital: chart `dxChart`, what comes next `dxNext`, operations `dxOperations`, `dxOperation` · Form F `lbForm` |
| Reception | Find a patient `fdFind` · Booked, with a slip `fdBooked` · Receipt `fdReceipt` · Admission `fdAdmitForm` · New bill `blNew` · Add a home visit `hvNew` · Counter sale `pmSale`, prescription on paper `pmPaper` |
| Nurse | First check `nuFirst` · Chart of the bed `nuChart` · Taking over `nuAccept` · Very high BP `nuHigh` · Jobs in the clinic `nuTodo`, `nuJob` · My patients `hvPeople`, `hvPerson` |
| Hospital Owner | Taken, due, month `owTaken`, `owDue`, `owMonth` · Decided `owDecided` · Pay, export `owPay`, `owExport` · Week of duty `mgWeek` · Quality `mgQuality` · Licences `mgLicences` · Add a patient in the set-up `suPatient` |
| Patient | Code from the clinic `code`, `codeFound` · Place in the queue `queue` · On the web, without the app `pxQueue` |

## For people to decide

The full list, with the place in the code for each point, is in [`app/OPEN.md`](app/OPEN.md). First these:

- **Clinician ⚕:** the allergy families and brands (D23), limits that call a doctor (D6, N2, N15), first check of a new patient (N3), growth ranges and vaccines (D4), how a doctor's note is put into plain words (P2).
- **Lawyer ⚖:** proof behind the clinic's code (A1), what a corrected prescription and a letter must hold (D2, D10), Form F (D21), H1 register, controlled medicines and returns (R14, R15), orders by phone (N5), admission without papers (R9), consent for a child or a parent (P1).
- **Aman:** the price of EMD's plans, the name of the Grievance Officer (P12), who reads the Hindi (A11), and whether lab technicians get the nurse's app (N16).

## How this was checked

| Step | Result |
|---|---|
| A robot opened each screen on a phone, 390 wide, in every place of work, and pressed every button two levels deep | 427 openings, 218 different screens, no crash. On `abhaScan` one press ended in an error of the robot's test, not looked into |
| Each result was read as the person who uses it, with its picture where the words were not enough | The findings above |
| About 40 short walks with typing, such as walk-in to signed prescription, allergy, low oxygen, home visit, admission, fee, day end | Marked **ran** |
| First pages and a few walks in the real web build, in Chromium | Works. Typing in screen-reader mode does not (A10) |
| 10 screens at computer width | Queue and beds use the space, bills do not (R17) |
| The project's own tests | All pass: 1,407 for staff, 872 for patients |
| Outside sources, opened on 29 Dec 2026 | Linked where used. NABH: 6th edition standards for hospitals, January 2025. Rivals were read on their own web pages, not tried |
| After building, 30 December: every screen of all five apps by the project's own tests, on a phone, a small phone with large letters and a computer, light and dark, in English and Hindi, and without internet | All pass: 1,948 for staff, 911 for patients, and the data behind them |
| New steps were walked by tests, such as code to records, order cancelled, "worse" to the doctor, sulfa stopped on the ward | Pass |

**Not checked:** a real phone, a screen reader, the Hindi texts, slow or no internet by hand, real users, a clinician, a lawyer. No robot walk was repeated after building. The console of EMD's own people is not one of the five apps and was left out. The people in the texts above are made up.
