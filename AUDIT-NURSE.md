# Audit of the Nurse app

_1 January 2027. Build 8, [PR #23](https://github.com/infroid/emd/pull/23) at commit cea67dd, sample data. Judged as the nurse who uses it, in each place the app adapts to. The findings describe build 8. What was built since then is marked ✅ and listed [below](#built-since)._

**Short answer:** it is calm, quick to learn, and no button or link is dead. But it is not safe to work with yet. In 17 places it shows a wrong fact or leaves the nurse stuck, and most of them appear only on the second or third step, after something was saved. Four come first: a patient who changes bed loses all doses, orders and vitals (N17), a dose is shown 5½ hours too early (N18), an old reading gets a new time (N20), and a very high BP can open an error page instead of the alarm (N21).

| 51 new points | How many |
|---|---|
| **Stops** | 17, all built |
| Slows | 31, one built, three partly |
| Later | 3 |

| Place | Ease | Look | Right facts and logic | Can a shift be finished? |
|---|---|---|---|---|
| Hospital ward | 4 | 4 | 2 | Not if a patient moves bed, comes back from theatre or gets a new order |
| Small clinic | 4 | 4 | 3 | Yes on a quiet day. The alarm for a dangerous value has gaps |
| Own practice, at homes | 4 | 4 | 3 | Yes for a dressing. Not for a drip ordered by phone |
| Home-care team | 3 | 4 | 3 | The same, and its week and supplies are those of the hospital |
| Lab (other job) | 4 | 3 | 2 | No. A tube that the technician starts never gets results |

_Out of 5, the auditor's own judgement, not a measurement._

```mermaid
flowchart LR
  T[Take over]:::part --> W[Ward list]:::part --> V[Vitals]:::part --> D[Doses]:::part --> O[New order]:::no
  V -- off --> C[Call the doctor]:::part
  W --> M[Move bed]:::no
  W --> TH[Theatre]:::no --> B[Back on the ward]:::no
  O --> H[Hand over]:::part
  Q[Clinic queue] --> QV[Vitals]:::part -- dangerous --> QA[Tell the doctor]:::part
  HV[Home visit] --> HW[Injection, dressing] --> HF[Fee]
  HV --> DR[Drip, order by phone]:::no
  classDef no fill:#f7c9c9,stroke:#b22,color:#000
  classDef part fill:#fbe6b8,stroke:#a70,color:#000
```

Red: the step breaks or stops. Yellow: it works, with a fault named below.

## Built since

1 January 2027, after Aman's yes to the serious faults. For the next build, not on a phone yet. Each has a test.

| No. | What the nurse has now |
|---|---|
| N17 | Everything goes along to the new bed: doses, orders, vitals, tasks, notes, results, fluids, the open call, theatre, the doctor's round, the bill. A bed that was left is empty for the next patient |
| N18 | Indian hours in all staff pages, also in the four other places |
| N19 | "Again from 5:05 PM" and "The most for one day is given" ⚕ |
| N20 | Each reading keeps its own time. What was not measured is not shown as new |
| N21 | Both BP fields are needed. The alarm shows only what was measured now |
| N22 | The patient stays on top in red, with "Tell Dr. Kulkarni", until the doctor is told |
| N23 | Limits by age, from Indian sources ⚕ |
| N24, N25, N26 | Three empty stops, "Not needed" for antibiotic, scan and side, and "Back on the ward" with the first vitals |
| N27 | The handover is read from the chart: every patient by name with the one thing that counts, the rest on a tap |
| N28 | A signed order becomes doses, and the round shows all hours of the day |
| N29 | An order by phone at a home: allergies are asked, checked and the order is read back ⚖ |
| N30 | A dangerous value keeps the visit open until it is written down who was told and what they said |
| N31 | Results can be typed for each tube, in numbers or in words |
| N32 | Only machines that do the test and passed their control today |
| N33 | The check of the shift stands on the bed page, in the chart, in the handover and above the next check |
| N36 | One count, read from the doses |
| N34, N42, N48 partly | The open call stays, "A doctor is here" ends it. Rita reads all 7 by name, still on Reshma's phone. "Allergies not recorded" shows in amber where an order is taken |

The limits and their sources: [`warning-limits-staff.md`](docs/findings/warning-limits-staff.md). They wait for a clinician. What else a person has to decide: [`app/OPEN.md`](app/OPEN.md).

## How to read this

Marks, levels and phases are those of [`AUDIT.md`](AUDIT.md#how-to-read-this). The numbers go on from N16 there, so one number always means one point. **Ran**: the steps were done and the fault was seen. **Seen**: it stands on the page. **Code**: read in the code only. ⚕ a clinician decides, ⚖ a lawyer decides.

## Fix first

1. **Wrong facts about a patient:** N17, N18, N20, N21. Small changes, and each could hurt somebody.
2. **Alarms that can be lost:** N22, N23, N30, N34.
3. **Theatre:** N24, N25, N26.
4. **Lists that are written by hand instead of read from the chart:** N27, N28, N36.
5. **Dead ends:** the drip at home (N29), the tube in the lab (N31).
6. **The first page says what is due now** (N40), because that changes the whole shift.

One cause stands behind many: things belong to a **bed number** or to a fixed sample list, not to the patient. Keeping them by patient closes N17, N27, N28 and N36 together.

## Findings

### Hospital ward

| No. | Level | Phase | What the nurse meets | Complete when | How |
|---|---|---|---|---|---|
| ✅ N17 | **Stops** | 3 | **A patient who changes bed loses everything** ⚕. Kavita goes from 307 to 302. Bed 302 says "Not measured yet" and "Nothing is ordered", and the round still says "Bed 307, 2 doses due". Only the bill goes along. The next patient in 307 would get Kavita's doses | Doses, orders, vitals, tasks, chart and calls follow the patient | Ran |
| ✅ N18 | **Stops** | 3 | **The time of an "only when needed" dose is 5½ hours too early** ⚕. Paracetamol given at 1:05 PM says "Last given at 7:35 AM". The app takes the hour of world time, not of India. It happens on every phone. The note "late" under a dose has the same fault | Indian time everywhere | Ran |
| ✅ N19 | **Stops** | 3 | **The same "only when needed" medicine can be given twice in one minute.** No question, no shortest gap, no most in a day ⚕ | The gap and the daily limit of the order, asked before "Given" | Ran |
| ✅ N20 | **Stops** | 3 | **Old readings get a new time** ⚕. Only the pulse is typed. The ward list now says "Oxygen 91%, 1:05 PM", although nobody measured oxygen at that time. N7 is only half closed | Each reading keeps its own time | Ran |
| ✅ N24 | **Stops** | 3 | **The theatre checklist starts at stop 2, with three answers already ticked** ⚕: names said, right side, antibiotic given. For every patient. The stop before sleep is never shown | Three stops, nothing ticked in advance | Ran |
| ✅ N25 | **Stops** | 3 | **"No" blocks a stop for good** ⚕. An operation that needs no antibiotic, scan or side mark can only go on with a false "Yes". The [WHO form](https://www.leapfroggroup.org/sites/default/files/Files/WHO_SafeSurgeryChecklistImplementationManual.pdf) has "Not applicable" for these three | "Not needed" as a third answer | Ran |
| ✅ N26 | **Stops** | 3 | **Nobody comes back from theatre.** After the last stop the patient is "Waking up", and the page has no button any more | "Back on the ward", with the first vitals | Ran |
| ✅ N27 | **Stops** | 3 | **The handover list is fixed** ⚕. After a good new reading of 97% it still says "Oxygen 91%, watch closely". A new patient, a move or a new order cannot appear | Made from the chart at that moment | Ran |
| ✅ N28 | **Stops** | 3 | **A new order never becomes a dose** ⚕. Furosemide 40 mg, once, ordered by phone: it stands under Orders, but not among the doses due. The round knows only 1:00 PM | Each order makes its doses, and the round shows the next hours | Ran |
| ✅ N33 | **Stops** | 3 | **The check of the shift disappears.** Pain, risk of a fall and sore skin are saved and no page shows them, not even the chart or the next check | On the bed page and in the handover | Code |
| N34 | Slows | 3 | "Call the doctor": opening it a second time starts the call again and wipes "is coming". "A doctor is here" writes nothing down. The three names are fixed | The open call is shown, with who came and when | Ran, wipe: code |
| N35 | Slows | 3 | Ready for theatre ⚕: the nurse can tick "Consent signed" while the surgeon's page has no consent. "Nothing eaten since 6 AM" stands there for everybody, also for an operation at 4 PM | Consent comes from the surgeon's page, the hour from the order | Seen |
| ✅ N36 | Slows | 3 | Javed Ansari: the ward list and the handover say "Two doses held", the round says "One held" | One count | Seen |
| N37 | Slows | 3 | Vitals on the ward have no pain, awake or confused, "on oxygen", sugar or weight ⚕. Two of these belong to the usual [early-warning score](https://www.rcp.ac.uk/media/ctulqqbn/news2-executive-summary_0.pdf). "Measure more" exists only in the clinic | The same "Measure more" | Seen |
| N38 | Slows | 2 | A lower BP above the upper one (80 over 120) is saved ⚕. 98.6 is refused as a slip, because only °C is known. Thermometers with °F are common (assumed) | "Turned around?" and °F | Ran |
| N39 | Slows | 3 | Farida, 62, chest pain, allergies asked: she is taken in after typing oxygen alone ⚕ | The first vitals ask for all, or why not | Ran |
| N40 | Slows | 3 | **The first page does not say what is due now.** "Vitals again, 1:00 PM" is late, and four doses wait. Both show only after opening a bed or another tab | A strip "Next hour" on top: doses, vitals, tasks | Seen |
| N41 | Slows | 3 | A wrong line in the fluid chart cannot be taken back. A wrong vital is written over without a trace ⚖ | Correct it, and the old value stays readable | Code |
| N42 | Slows | 3 | Rita takes over on Reshma's phone, without signing in. So N9 is only half closed. She reads 4 lines for 7 patients, and the lines carry a bed but no name. Afterwards the ward still says "Mine 7" | Rita accepts on her own phone, all patients with names | Ran |
| N43 | Slows | 2 | IV line: "4 of 20" in Supplies, "18 left" in Items used. Two are used and saved, and it still says 18 | One stock | Ran |

### Small clinic

| No. | Level | Phase | What the nurse meets | Complete when | How |
|---|---|---|---|---|---|
| ✅ N21 | **Stops** | 2 | **A dangerous BP opens an error page** ⚕. Farhan, Measure more, upper BP 190, lower left empty, Save: the alarm page breaks. Meena has an old lower value, so her alarm says "190/82", half today and half from the last visit | Both BP fields are needed, and the alarm shows only today's | Ran |
| ✅ N22 | **Stops** | 2 | **The alarm can be closed with X, and nothing stays** ⚕. BP 182/120, Close: Lata is under "Done", without a mark. "Goes in next" is only a sentence, the queue does not change | She stays on top in red until the doctor is told | Ran |
| ✅ N23 | **Stops** | 2 | **No alarm for a child, whatever the value** ⚕. Kabir, 1 year, oxygen 80 and 41 °C: saved as done. The page says so only in a small line | At least oxygen and temperature alarm for children, the rest by age | Ran |
| N44 | Slows | 2 | The injection page does not show a known allergy. It only asks for a tick "none to this". The batch is filled in, nobody scans it. "Waits 15 minutes" is a line, without a clock or "reaction" | Allergy on top, scan the batch, a 15-minute clock | Ran |
| N45 | Slows | 2 | An injection is written down in three ways: two scans on the ward, ticks with place and batch in the clinic, two ticks at home | One way | Seen |
| N46 | Slows | 2 | Queue: always the BP picture, also for weight and height. No waiting time, no doctor or room | The picture of what is asked, minutes waited, room | Seen |

### At homes: own practice and home-care team

| No. | Level | Phase | What the nurse meets | Complete when | How |
|---|---|---|---|---|---|
| ✅ N29 | **Stops** | 3 | **An order by phone is impossible at a home.** Vimal's drip: after "Call the doctor" the same sheet stays, and only "Leave it out" is left ⚖ | The order page of the ward, with "I read it back" | Ran |
| ✅ N30 | **Stops** | 3 | **BP 190/125 at a home can be closed and forgotten** ⚕. "Stay until a doctor has answered" has a Close. The visit can then be finished, and the page shows a tick | Who was called, what they said, before the visit can end | Ran |
| N47 | Slows | 3 | Plan a visit: at 1:05 PM it offers 8:00 AM today and accepts it. Two visits at the same minute too. The distance is "0 km". An insulin patient gets "Vitals, Dressing". No way to change or cancel it | A free hour from now on, the right task, change and cancel | Ran, task: code |
| N48 | Slows | 3 | Allergies typed as "none" become a red "none allergy". Where nobody asked, the visit shows nothing at all (Rohit, Vimal) ⚕ | "None known" as a choice, and "Not recorded" in amber | Ran |
| N49 | Slows | 3 | "This month ₹23,800" on 12 June is the sum of the last four weeks. The bars have no amount and no week | The month from the 1st, a number on each bar | Seen |
| N50 | Slows | 3 | A request 6.1 km away, although the area is 6 km, for ₹400, although the own fee is ₹500. "Not for me" removes it with one tap | Only requests that fit, and Undo | Ran |
| N51 | Slows | 3 | Two visits can be "On the way" at the same time, and both families are told | One at a time | Ran |
| N52 | Slows | 3 | "Call" dials the same number at every home, the one of EMD's support | The patient's number | Code |
| N53 | Slows | 3 | **Opened without internet, each page only says "This page needs the internet"**, also the address of the next home. Vitals and Items used still open, with "307" in place of the name ⚕ | Today's list, addresses and allergies stay on the phone ⚖. No form without a name | Ran |

### In every place

| No. | Level | Phase | What the nurse meets | Complete when | How |
|---|---|---|---|---|---|
| N54 | Slows | 2 | My week: the clinic and the home team see the week of Ward 3, with "Ward 3, 2:00 PM" to say yes to. A shift that runs now can be given away, also to people who work that evening or night | The week of this place, only free people | Ran |
| N55 | Slows | 2 | Supplies: the clinic and the home team get the ward's list, with IV lines | Each place its own | Seen |
| N56 | Slows | 2 | Notices that lead nowhere: "Suresh Patil is on the ward now" (no such patient), "Anil Kumar booked a visit" (no such request), "New task from Dr. Nair" (the tasks come from Dr. Kulkarni and Dr. Joseph), "Vikram Shinde, new sample needed" (no such tube) | Each notice opens its own case | Ran |
| N57 | Slows | 2 | Help names buttons that are not there: "Call the doctor" in the clinic and at homes, "Change place" (it is called "Where I work") | Help for each place | Seen |

### Lab

| No. | Level | Phase | What the technician meets | Complete when | How |
|---|---|---|---|---|---|
| ✅ N31 | **Stops** | 3 | **A tube that is put on a machine never gets results.** Vikas More: "Look over the results" stays grey for good. The same for a person who walks in | Values can be typed, or come from the machine | Ran |
| ✅ N32 | **Stops** | 3 | **Any test goes on any machine** ⚕. A liver panel can be sent to "Suvidha Lab", which does thyroid and rare tests. Rekha's blood count runs on Machine 2, whose control is due, and that machine says "0 running" | Only machines that do this test and passed today | Ran |
| N58 | Slows | 3 | "Could not collect, no vein found" changes nothing in the round. All tubes carry the same hours. "Box at 5 °C" is fixed | The reason on the list, real times | Ran, times: seen |

N16 is still open: a technician looks for a lab app, not for a nurse's.

## Look and ease

**First two seconds:** quiet, clean, one clear button on each page. It looks like one product in light and dark. What is missing for "impressive" is information in pictures: the ward is seven equal rows, and only one has a picture.

| No. | Level | What the eye meets | Better |
|---|---|---|---|
| N59 | Slows | **Wrong pictures** ⚕. Oxygen is a helper with a wheelchair. Medicines for the drip and the nebuliser are tablets. A blood tube is a vaccine bottle, and the yellow and purple tubes are the same flask. "Vitals" is lungs, a monitor or a BP cuff, depending on the page | One true picture for each: mask, vial, nebuliser, tube with its real cap colour |
| N60 | Slows | **The allergy is the faintest line on the page**: 14 px, grey, no surface, with a small red mark. It is the fact that must not be missed | A red pill beside the name, on every page of this patient |
| N61 | Slows | **The bed page is 1,800 px long with 171 words.** The median page of this app has 39. Each of eight orders repeats the doctor and the time. It shows three of six vitals, BP is missing | Six vitals as small bars, orders folded into one line with a count |
| N62 | Slows | Vitals form: the last values stand in the fields and look typed. There is no Save button until something is typed. Half the page is empty | Last value as a small line under the field, Save always there, large keys |
| N63 | Later | Colours without a key: the bar on top of Handover, and red for a held dose in the round, although holding was right | Amber for held, words or no bar |
| N64 | Later | "Hold" and "Refused" are plain links, while they are two of the three answers | Two quiet buttons |
| N65 | Later | On a small phone with large letters, the words in the bottom bar get three different sizes and touch each other ("RequestsPatients") | One size, or shorter words |

**To make it impressive without adding words** (suggestions, in this order):

1. Ward: a small ring for each bed (vitals fine, due, off) in place of the grey number, and the strip "Next hour" on top (N40).
2. Bed: the six vitals of the last 24 hours as tiny lines, so that a fall is seen before it is read.
3. Home visits: the three homes of the day on one small map with the order of the way.

## Reading, touch, language

| Check | Result |
|---|---|
| Touch targets | All 700 buttons and fields that were measured are at least 48 px |
| Contrast, light | Text 13.6, grey text 6.7, red 6.7, amber 6.9, violet 7.6 to 1. All above 4.5. White on the brightest corner of the red button is 4.2 |
| Contrast, dark | Text 12.9, grey text 6.8, red 7.4, white on violet 4.9 to 1. All above 4.5 |
| Dark, 320 px wide, letters 1.3 times, 1280 px wide | 72 openings each, no page overflowed, no error. Only N65 |
| Keyboard | The field that is active has a clear violet edge |
| Screen reader | N66, Slows: **bed numbers and tokens are not spoken.** "Oxygen 91%, 2 litres, watch closely" in the handover says no bed and no name. Not tried with a real screen reader (A10) |
| Hindi | N67, Slows: half Hindi. Tasks, ward news, how to give a dose and why a patient is here stay English. "Grey" has two words, धूसर and स्लेटी, on the same form. A Hindi reader is still needed (A11) |

## Each screen

| Screen | Good | To fix |
|---|---|---|
| `nuWard` | Mine and all at one look, the board on a computer shows 24 beds | N20, N36, N40 |
| `nuBed` | The red button is always in reach | N17, N34, N60, N61 |
| `nuGive` | Two scans before "Given", reasons for not giving | N18, N19, N59, N64 |
| `nuRound` | Progress at one look | N28, N63 |
| `nuVitals` | "Save and call the doctor" when off, a slip is asked again | N20, N23, N37, N38, N62 |
| `nuFirst` | Short, allergies first | N33, N39 |
| `nuChart` | Results, medicines, fluids and notes in one place. It opens on Fluids | N33, N41 |
| `nuTheatre`, `nuStops` | Read aloud, short words | N24, N25, N26, N35 |
| `nuHandover`, `nuAccept` | Accepted line by line | N27, N42, N66 |
| `nuAsk`, `nuUse` | One tap to order what runs low | N43, N55 |
| `nuQueue` | The next person is large, one button | N22, N46 |
| `nuHigh` | The clearest page of the app: one number, one button | N21, N22, N23 |
| `nuTodo`, `nuJob` | Place and batch of a needle are kept | N44, N45 |
| `hvToday` | The next home first | N47, N51, N53 |
| `hvVisit` | "Not safe" with 112 first, wound note with picture | N29, N30, N48, N52 |
| `hvAsk`, `hvArea` | No name or address before the yes | N50 |
| `hvPeople`, `hvPerson` | What was done, with pictures | N47, N48 |
| `hvMoney` | Who owes what, "they paid" | N49 |
| `lbSamples`, `lbSample`, `lbEnter` | A far-off value is typed twice | N31, N59 |
| `lbRound`, `lbCollect` | Person first, then each tube | N58, N59 |
| `lbMachines` | A failed control stops the machine | N32 |
| `stMe`, `stOwn`, `stWhich`, `stPin`, sign-in | Short. An unknown address lands on the first page | None |
| `stWeek`, `stHelp`, `stNotices` | Yes or no in one tap | N54, N56, N57 |
| `stWrong` | Four short questions | None |

## Points of the earlier audit

[AUDIT.md, section 3](AUDIT.md#3-nurse-app) says that N1 to N15 are built. The screens are there. Ten of them stop half way:

| Closed | Only half closed, and by which new point | Open |
|---|---|---|
| N1, N4, N10, N13, N14: seen working | N2 (N21 to N23), N3 (N33), N5 (N28), N6 (N17), N7 (N20), N8 (N18, N19), N9 (N42), N11 (N54), N12 (N43), N15 (N31) | N16, A10, A11 |

## Good, keep it

- Two scans before "Given", and a reason for every dose that is not given.
- An order by phone is read back and checked against the allergy. Septran and Bactrim DS were both stopped for a sulfa allergy (ran).
- Low oxygen on the ward turns the button into "Save and call the doctor".
- "Not safe" at a home, with 112 first.
- No name and no address before the nurse says yes to a request.
- Every page has a clear empty, offline and failed state, apart from N53.

## The same fault in other apps

N18 comes from reading the hour of `now` without changing it to India. The same fault stands in four more places: planning an operation, the hour on the page for a patient who goes home, a person who walks into the lab, and the control of a machine ([list](#where-in-the-code)). Read in the code only.

## For a clinician, a lawyer and Aman

- ⚕ **Clinician:** the shortest gap and daily limit of "only when needed" medicines (N19), which vitals a ward needs (N37), limits for children (N23), what must be measured on arrival (N39), the words of the theatre stops (N24, N25).
- ⚖ **Lawyer:** how a corrected value stays visible (N41), an order by phone at a home (N29), what may stay on a nurse's own phone without internet (N53).
- **Aman:** whether the lab becomes its own app (N16). Recommended: ask two technicians first, as written in `AUDIT.md`.

## How this was checked

- 88 openings of 40 screens in 5 places of work, and 661 presses, each button once: no dead button, no broken link, no error.
- About 70 tasks done step by step by a script, for example "move Kavita, then look at the round". This is where the faults marked **ran** come from.
- The same screens in Hindi, dark, on a 320 px phone with large letters and 1280 px wide. 32 openings each with no data, without internet and with a failing server.
- The release build in a browser: sign in, ward, bed, vitals, dose, a wrong address. No error.
- **Not checked:** the app on a real phone, a screen reader, real nurses, a Hindi reader, a clinician, a lawyer. The sample has no child on the ward and no twins or people with the same name.

## Where in the code

Paths are below `app/apps/provider/lib/`, as they were in build 8.

| No. | Place |
|---|---|
| N17 | `features/nurse/widgets/bed_more.dart:41` moves the bed and the bill, `shared/ward.dart:279` |
| N18 | `features/nurse/widgets/dose_card.dart:60` and `:95`. The same: `features/visits/widgets/home_patient_view.dart:78` (N47), `shared/operation_sheet.dart:75`, `features/patients/widgets/leave_lines.dart:57`, `features/lab/lb_machines_screen.dart:86`, `features/lab/widgets/walk_in_sheet.dart:38`. The right way is `.india` in `packages/emd_core/lib/src/india_time.dart`, as `features/day/dx_block_screen.dart:31` does |
| N20 | `save` in `shared/vitals.dart`, one `at` for all values |
| N21 | `features/nurse/nu_high_screen.dart`, `pressure!` |
| N23 | `grownUp` in `shared/vitals.dart` |
| N24 | `features/nurse/nu_stops_screen.dart:22` and `:23` |
| N26 | `features/nurse/nu_theatre_screen.dart`, no button for the stage "recovery" |
| N27 | `features/nurse/care_controller.dart:68`, a fixed list |
| N28 | `shared/doses.dart:45`, only 1:00 PM |
| N33 | `assessmentsProvider`, written and read only in `features/nurse/nu_first_screen.dart` |
| N34 | `CallDoctorSheet` in `features/nurse/widgets/bed_view.dart:180`, `call` in `shared/calls.dart:46` |
| N47 | `features/visits/people_controller.dart:74`, the same two tasks for everybody |
| N49 | `features/visits/area_controller.dart:51` |
| N52 | `features/visits/hv_visit_screen.dart:103` |
