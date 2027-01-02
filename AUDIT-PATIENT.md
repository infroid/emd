# Audit of the Patient app (EaseMyDisease)

_1 January 2027. Build 8, code state `cea67dd` ([PR #23](https://github.com/infroid/emd/pull/23)), with made-up data and a pretend server. Everybody in this text is made up. The findings describe build 8. What was fixed since stands under [Fixed since build 8](#fixed-since-build-8). It goes on from [`AUDIT.md`](AUDIT.md#5-patient-app), section 5, and its numbers: P1 to P20 are there, P21 to P62 are new here._

**Second round on build 9:** [Is each thing where it is needed?](#second-round-is-each-thing-where-it-is-needed), P63 to P79.

**Third round on build 11:** [Used as a patient on a real phone](#third-round-used-as-a-patient-on-a-real-phone), P80 to P109.

**Who it is for:** Aarav, 35, with diabetes and asthma, on nine medicines, one of them insulin. One app, 101 screens.

## Short answer

- **It looks finished, calm and made by one hand.** The 3D body, the dose ring and the SOS page are the best parts.
- **Nothing crashes, and no button opens a wrong page.** 1,895 presses on 101 screens, 50 tasks with typing, and a run in a real browser.
- **It is not safe yet for a real patient.** Dangerous readings, an allergy and the medicine count are handled as if nothing had happened.
- **42 new findings:** 10 could harm somebody or stop the task, 29 slow the person down or cost trust, 3 can wait. Of the 20 earlier patient points 14 hold, 3 hold in part, 1 is open and 2 wait for a later phase ([below](#the-earlier-points-looked-at-again)).

| Judged for | Out of 10 | Why |
|---|---|---|
| Ease of use | 7 | One question on a page, few words, daily things in 2 or 3 presses. Body map, To do and Medicines are hard to find (P48, P49) |
| Look | 8 | Own 3D objects, one style, a complete dark mode. Held back by half-empty pages and a crowded Body map (P56, P57) |
| Links and buttons | 8 | 93 of 101 screens are reached from Home, the other 8 need a special moment. Some ways end nowhere (P37) |
| Right logic | 5 | The 10 findings that stop, and dates and counts that disagree |
| Words | 8 | Short, plain, honest about what is not known. Some things have two names (P41) |
| Access for all | 6 | Contrast and touch sizes pass. Large letters and small phones do not (P59) |

_The marks are my judgement, not a measurement._

**Fix these ten first.** They are in the order of harm, not of work.

| | What happens today | No. |
|---|---|---|
| 1 | Oxygen of 82 % is saved like any other number, without a question or a word about help ⚕ | P21 |
| 2 | Sugar of 45 asks to measure again. The second one, 42, is saved in silence ⚕ | P22 |
| 3 | A medicine the person is allergic to is added in one press, and carries no mark afterwards ⚕ | P23 |
| 4 | "Order refill" on one medicine puts three into the order, one of them already on its way | P24 |
| 5 | "Chest pain" finds nothing in Search, Doctors and Help ⚕ | P30 |
| 6 | Eye drops for three and a half days do not count as running low ⚕ | P25 |
| 7 | "30 left" stands on medicines nobody has counted ⚕ | P26 |
| 8 | The meal partner gets all nine medicines, but not the peanut allergy ⚕ ⚖ | P31 |
| 9 | After three doses of a medicine for two a day, the page still says "1 of 2 doses taken" ⚕ | P27 |
| 10 | A new account shows somebody else's heart values in the Body map | P28 |

## Fixed since build 8

State of 1 January 2027, on the branch of [PR #31](https://github.com/infroid/emd/pull/31), not yet on a phone. The findings below stay as they were written.

| No. | Now | Still open |
|---|---|---|
| P21, P22 ⚕ ⚖ | Each dangerous reading opens a page that says "Low" or "High", one thing to do now and the signs for 112, also the second time in a row. Oxygen stands under _Breathing_. The limits are published Indian ones, each with its source: [`warning-limits.md`](docs/findings/warning-limits.md) | A clinician confirms the limits and words, a lawyer the question of medical software |
| P23 ⚕ | The last step asks "You are allergic to penicillin. Add it anyway?" The mark stays on the list, on the page and in the dose sheet | A licensed list of Indian medicines. Until then a medicine the app does not know says "Not checked against your allergies" |
| P24 | Only the medicine that was pressed is in the order. What is on its way or cannot be ordered says so | |
| P25 ⚕ | Where the plan is known, running low counts in days, 7 before the last dose | A clinician confirms the 7 days |
| P26 ⚕ | The count starts empty. Without one the page says "Not counted" and promises no alert | |
| P27 ⚕ | Extra doses count: "3 taken, 2 planned". One more than planned gets its own question | A clinician confirms the words |
| P28 | Signing up leads to an empty account. The Body map says "No values yet" and offers "Add a record" | |
| P30 ⚕ | Words of danger show "Call 112" and SOS on top in Search, Doctors and Help, in English, Hindi and Hindi in Latin letters. Thoughts of suicide lead to Tele-MANAS, 14416. Common complaints lead to a kind of doctor | A clinician completes the lists |
| P31 ⚕ ⚖ | The meal partner gets the food allergies, and only the medicines a diet depends on. Without a food allergy on record the page asks for it | A clinician confirms the lists, a lawyer what may be sent |
| P33 | A dose without an amount is not counted, so the day can be done. Home says "No dose recorded, ask your prescriber" when it comes near | It is still missing in _Reminders_ |
| P48, P49 | The 3D body stands on Home, with the readings on one side, _Your health_ and _To do_ on the other. "Take" is a key. _Medicines_ is one press away, which also answers P9 | Memory and battery on a real phone |

## Second round: is each thing where it is needed?

_2 January 2027 (IST), on build 9, code state `2d6a787`. Aman asked for a Home with more room for the body, and whether good things stand in odd places. This round looks only at finding and doing things, from the first press to the last. Findings P63 to P77._

### Short answer

- **Nothing is broken, and much is one shelf off.** 101 screens, all opened, every key pressed, no crash. But pages are sorted by how the app was built (ABHA, Records, Settings), not by what the person is doing at that moment.
- **The visit is the clearest case.** It is spread over five places: Doctors (a small calendar without a word), Home, Records, ABHA and the queue.
- **Home is rebuilt.** The body has the room, single readings are gone, one key lights up. _Your health_ has what needs a look on top.
- **One rule answers nearly all of it:** _a thing stands where the person is when they need it. It has one home. A shortcut exists only for the moment it is needed._

### What a visit looks like to the patient

```mermaid
flowchart LR
  subgraph now[Build 9]
    direction LR
    A1[Booked visit<br/>Doctors, small calendar] --> A2[Check in<br/>Records, More] --> A3[Clinic code<br/>Records, More] --> A4[Consent forms<br/>Records, More, Kept in this app]
  end
  subgraph then[Suggested: one place, Your visits]
    direction LR
    B1[Next visit<br/>on top of Doctors] --> B2[Check in<br/>on the visit, on its day] --> B3[Clinic code<br/>in Your visits] --> B4[Consent forms<br/>in Papers]
  end
  now ~~~ then
```

### Where the three things go

| Thing | What it does | When it is needed | Build 9 | Suggested home | Shortcut |
|---|---|---|---|---|---|
| **Check in at a counter** | Scans the hospital's code, shares the name through ABHA, gives a number | Standing at the desk | Records, More | **Your visits** | On the visit's row in Home and Doctors, only on its day. Stays in ABHA |
| **Code from a clinic** | Brings the visit and its prescription into the app | After a visit that was not booked here | Records, More | **Your visits** | In _Add a record_, because it adds one. On the first day it stays on Home |
| **Kept in this app** | A drawer with five things | Never as one thing | Records, More | **None. It goes away** | |
| - Insurance, Emergency contacts | | | There, and under You | You | |
| - Self-tracking | | | There, and on Home | Your health | |
| - Directives, Consent forms | | | Only there | **Papers** in Records | |

Then _More_ is gone from Records, and Records holds records only.

**What it costs:** the clinic code is three presses away instead of two. That is right for something used a few times a year. A check-in on the day of the visit is one press instead of two or three.

**The other way:** both keys straight on the Doctors page. One press fewer, but _Find a doctor_ moves half a page down, every day, for something used a few times a year.

**Decided by Aman on 2 January 2027: Your visits.** Built the same day, see [Done in this round](#done-in-this-round).

### Presses for what people do

Counted from Home, by the robot. "Then" is the suggestion, where there is one.

| To do | Build 9 | Then |
|---|---|---|
| Take the dose that is due, call SOS | 1 | 1 |
| See what needs a look | 1, and only two readings | **1, sorted** |
| Write down a sugar value | 2 | 3 (P77) |
| Check in on the day of the visit | 2 from Records, 3 from the visit | **1** |
| See all visits | 2, behind a key without a word | 2, with a word |
| Enter a clinic code | 2 | 3 |
| Search everything | 2, through another tab | **1** (P67) |
| See the week | 4, through the settings of reminders | **2** (P68) |
| Change a reminder | 2 under You, 3 from a medicine | **2** from Medicines (P69) |
| Find an order that is on its way | 3 | 2 |

### Findings of the second round

| No. | Level | What the patient meets | Complete when | Seen |
|---|---|---|---|---|
| P63 | Slows | **Good things under "More" in Records.** Code from a clinic, Check in at a counter and Kept in this app have nothing to do with reading a record | As in the table above | ran |
| P64 | Slows | **The visits are hidden.** Doctors opens with "Find a doctor", also for somebody who sits in the waiting room. The booked visit is behind a calendar without a word. It is called Appointments, Your appointments and Visits (goes on from P41) | Doctors starts with the next visit. One name: Your visits | picture |
| P65 | Slows | **Two numbers for one visit.** The booked visit says A7. Checking in at the counter for the same visit gives A-142. Which one will they call? | Checking in from a booked visit keeps its number. Needs a change in the contract | ran |
| P66 | Slows | **Kept in this app says where data lies, not what it is.** Three of its five things also stand elsewhere, and the other two are papers | The drawer is gone | ran |
| P67 | Slows | **No search on Home.** It opens from Records, Doctors and Pharmacy, each looking mostly for its own things. With P53, a person who is lost has no way to ask | A search key beside the bell, which finds pages too | ran |
| P68 | Slows | **The week and the morning brief are in the settings.** _Your week_ opens only from Reminders, four presses deep. The brief opens only from a notice or from Reminders | _This week_ stands in Your health | ran |
| P69 | Slows | **Medicines has no way to its reminders.** They are under You, Settings | A bell on the Medicines page | picture |
| P70 | Slows | **Two doors to the same list, and a circle.** _Wellness_ in Records holds only the readings that Your health shows too. Your health has a key _Records_, though Records is always in the bar | Wellness leads to Your health. The key _Records_ goes | picture, code |
| P71 ⚖ | Slows | **Who can see my records? Four pages know a part:** ABHA Consent, Privacy, Who looked, and "Shared with" in Records | One page, _Who can see_, under You. The others lead there | ran |
| P72 ⚖ | Slows | **Emergency access is set in three places:** ABHA, Medical ID and Family. Nobody can say at a glance what a hospital would see | One page for it, with SOS and Medical ID | ran |
| P73 ⚕ | Slows | **Counts that answer different questions look alike.** Your health says 3, the body has 4 amber dots (values to ask a doctor about), To do says 2. The late foot check is in two of them | The dots and Your health follow one list, or the dots have another colour. A clinician decides which values count | ran |
| P74 | Later | **From ABHA sorts by where a record came from.** Nobody looks for a report by its source | A filter, and a small mark on the record | picture |
| P75 | Later | **Three names for one thing:** Today's read, Short reads for you, Research | One name | picture |
| P76 | Later | **An order on its way is hard to find:** Medicines, Order medicines, a clock without a word | It stands on top of Medicines until it has arrived | ran |
| P77 | Slows | **Writing a reading down takes one press more since Home is calmer.** It was a press on the ring and _Add_. Now it is Your health, +, and the value | Watch it with real patients. If it hurts, a reminder on Home with _Add_ at the usual hour, and nothing for the rest of the day | ran |
| P78 | Stops | **The body map turns grey.** Opening a part a second time stops the drawing, and it stays grey after Back. Seen by Aman on a Pixel 7 with build 10, in the code since build 8 | The part comes out every time. If the drawing fails for another reason, the still picture takes its place | phone, its log, ran |
| P79 | Slows | **Good features stay unseen.** Home ends after three rows, so nobody learns from it that there is a morning brief, a meal plan or a list of who saw the records | The next steps, and below them every part of the app, the most used first | Aman |

### Done in this round

| No. | Now | Still open |
|---|---|---|
| Aman's ask | Home: the body takes 44 % of the height instead of 37 %, and is drawn about 40 % larger (measured on pictures of a 390 by 844 screen). Fasting sugar and Blood pressure are gone. _Your health_ stands beside the head and lights up as soon as one thing needs a look: amber with the number, red and by name when a reading is dangerous | A real phone |
| P63, P64, P66 | Doctors starts with the next visit. _Your visits_ has Check in and Clinic code. _Add a record_ has Clinic code too. _More_ and _Kept in this app_ are gone, directives and consent forms are in _Papers_. One name: Your visits | |
| P65 | Checking in for a booked visit keeps its number and opens the queue. On the day Home and Doctors offer _Check in_, then _Queue_ | ⚖ Whether a counter of ABDM can give back the number of a booking is to be tried with a real hospital |
| P67, P53 | A search key on Home. The search finds 28 pages, also by another word, such as "appointment" or "upload" | |
| P68, P69, P70 | _Your week_ stands in Your health. Medicines has a key to its reminders. _Wellness_ in Records is called _Readings_ and opens Your health, the key back to Records is gone | |
| P46 | The light of the scan goes off without an error. The cause was the pretend phone, which spoke while the page was being taken away | |
| Aman's ask ⚕ | Your health: what needs a look on top, dangerous first, then the furthest past its target, then values of the lab, then late check-ups. Below it the last values, then the topics | A clinician confirms the order |
| P78 | The true form of a part is taken out of its old place before it is hung in the new one (`hang` in `emd_body3d`), with a test that failed before. An error while drawing brings the still picture back | Build 11 on the phone, and its memory after many parts |
| P79 | Home has _Next steps_ (the visit, medicines that run low, the two most pressing things to do, the read), and under it _Everything in the app_: 28 keys. The most opened come first. The order is made when Home opens and never changes while one looks at it. It is counted on the phone only, and gone after signing out | Whether keys that change places help or confuse: with real patients |
| P59 | Home and Your health hold with letters at 1.5, at 320 wide and in Hindi. The dose that is due stays in the first view | The other pages |

### What is next

1. **Who can see, and emergency access, as one page each** (P71, P72). Before real data, with the lawyer.
2. **One count** for the dots on the body, Your health and To do (P73), with a clinician.
3. The rest with real patients: add three tasks to the app test of [PR #15](https://github.com/infroid/emd/pull/15): "check in", "your clinic gave you this code", "what needs your attention?"

## Third round: used as a patient on a real phone

_2 January 2027 (IST), 4:15 to 5 PM, build 11 on Aman's Pixel 7. The app was used through real jobs, once as Aarav and once as a new user. No app code was changed. Findings P80 to P109. The feelings are my judgement: I am not a patient._

### Short verdict

Aman's aim was "comprehensive and systematic and not too overwhelming".

- **Comprehensive: yes.** I missed no page for a normal week with diabetes. For a bad day with asthma there is too little (P85, P102).
- **Not overwhelming: yes on a page, no in two places.** Most pages ask one thing. The menu of 28 keys on Home (P108) and the anatomy on the body pages (P101) are too much.
- **Systematic: not yet.** Each page is good alone, but the pages do not know of each other. An allergy, a blood pressure, a share and a thing to do each live in several places that disagree (P82, P83, P88, P90). This is the main result of the round.
- **Not ready for a real patient.** 10 points stop somebody or could harm. One of them freezes the app.

| Part | How it felt |
|---|---|
| Doses of the day, Medicines, refills | Clear and quick, until a dose is late |
| Low sugar page, SOS page, words of danger in the search | Calm, and right for that moment |
| Your week, family, insurance, adding an old paper | Pleasant. The best pages to show to somebody |
| Consent and sharing | Each page clear, the whole confusing |
| Visits | Clear up to the payment, then it freezes |
| Body parts | Beautiful, then a lesson in anatomy |
| First day | Friendly start, then hard questions for somebody older |

### What a visit should bring, and what it brings

The code of Asha Clinic was typed in. It is the one moment where the clinic and the patient share a record, so it matters most.

```mermaid
flowchart LR
  C[Code from the clinic] --> A[Doctor's note] & B[New tablet in Medicines<br/>and Medical ID] & N[Next visit, 26 Jun]
  C -.-> X[152/94 in Your health] & Y[High blood pressure<br/>in Medical ID] & Z[Blood test and daily<br/>blood pressure in To do]
  classDef no fill:#f7c9c9,stroke:#b22,color:#000
  class X,Y,Z no
```

Red does not arrive (P83).

### Findings of the third round

"Others" says who else is touched. Advice is one of: fix, simplify, keep, later.

| No. | Level | What happened | Others | Advice |
|---|---|---|---|---|
| P80 | **Stops** | **Booking with "At the clinic" freezes the app,** in 2 of 2 tries. "Booking your visit", then a dead page, and Android offers to close the app. After about 20 seconds the visit is booked. With UPI it did not happen (one try). Cause, from the log and the code: `payment_screen.dart` and `booking_done_screen.dart` each build the other while the order is not yet known as booked | Reception: people press again, or call | **Fix first** |
| P81 ⚕ | **Stops** | **A late dose leaves Home after one hour.** Then only a small red arc is left, and the large key "Take" offers the 8 PM Metformin five hours early (`doses.dart:87`) | Doctor: the share of doses taken is wrong | **Fix.** A late dose stays until it is taken or skipped. A clinician says for how long |
| P82 ⚕ | **Stops** | **Two lists of allergies.** Records has Peanuts, Latex and Penicillin. The Medical ID, which an emergency doctor sees, has no Latex. An allergy added there does not reach Records. Hospitals want to know of latex [before any treatment](https://www.cuh.nhs.uk/patient-information/information-for-patients-with-latex-allergy/) | Doctor, Nurse: they need one list | **Fix.** One list, shown in both places, the severe one first |
| P83 ⚕ | **Stops** | **The clinic's findings stay in the note.** The note says 152/94, "still too high". _Your health_, the heart and the page for the doctor go on showing 124/79 as fine. The illness, the blood test and "blood pressure every morning" arrive nowhere either | Doctor: this is the shared record that EMD promises | **Fix,** in the contract too |
| P84 ⚕ | **Stops** | **20 units of insulin can be marked six hours early, minutes after a sugar of 52,** without a question | Doctor | **Fix.** A clinician writes the question |
| P85 ⚕ | **Stops** | **The reliever inhaler, five times within a minute,** brings no advice and no way to the asthma plan. With one dose left it says "Running low" and stands last in the row | Doctor: needs to hear of a bad day | **Fix.** A clinician sets the limit |
| P86 ⚕ | **Stops** | **"I did not take it", on the sheet of the evening dose, deletes the morning dose** in one press, without undo | Doctor, Family | **Fix.** Name the dose, offer undo |
| P87 ⚕ | **Stops** | **A medicine for once a week cannot be entered.** Vitamin D is given that way, [60,000 IU a week](https://pmc.ncbi.nlm.nih.gov/articles/PMC6618212). The person would be reminded every day | Doctor, whose prescription must fit | **Fix.** Days of the week |
| P88 ⚖ | **Stops** | **Sharing does not know what is already shared.** Dr. Rao has reviewed the lipid panel and opened it yesterday, and her hospital already has a share of test reports. The app still offers to share it with her, says "Nothing is shared yet", and makes a second share that looks the same. Stopping one says "The way to Dr. Amita Rao closes", but the other one and the hospital's stay open | Doctor: gets the same thing twice | **Fix,** with P71. One row per person, and _Stop_ says what stays open |
| P89 | **Stops** | **Back on Home ends the app, and everything is lost:** signed out, the new account and its medicines gone. Known for a restart, but here one press does it | Every test with a real person, [PR #15](https://github.com/infroid/emd/pull/15) | **Fix before that test.** Keep the data on the phone, or ask before leaving |
| P90 | Slows | **Five places say "something waits for you",** and Home knows one. Not in _To do_ or _Next steps_: a consent request, the insurer who wants a paper, _Family, 1 to check_, and the tests from the clinic | Doctor, Reception, insurer: they wait for an answer | **Simplify.** _To do_ holds all of it |
| P91 | Slows | **The number A-142 is gone after Done.** It is not in _Your visits_, Home or Notifications | Reception: "What is my number?" | **Fix** |
| P92 | Slows | **Check in works four days early without a word.** On a booked day, the code of another hospital gives another number without a hint | Reception: a wrong person in the queue | **Fix.** Say "Your visit is on Tuesday" |
| P93 | Slows | **Booking hides the day.** "Move to 4:30 PM" and "Continue, ₹500" do not name it, and the first free time is already chosen. Nothing says that this doctor already has a visit. What was typed under "What is it about?" is lost when the sheet closes | Reception: wrong bookings | **Fix** |
| P94 ⚕ | Slows | **Late or left out: no help.** Nothing says whether to take it now, and "I skip it" does not exist. Afterwards the card says "Taken, Metformin at 8:00 PM", which reads as taken at 8. The history says "1 missed", against the app's own rule "not marked" | Family reads the same words | **Fix.** The words with a clinician |
| P95 ⚕ | Slows | **The dose of a medicine cannot be changed.** There is only _Correct the count_, _Mark as finished_ and _Delete_ | Doctor: changes doses at most visits | **Fix.** From the clinic it should come by itself |
| P96 ⚕ | Slows | **The page of a medicine does not say what it is for,** nor whether to take it with food. "Generic, save 60%" leads to a page that says it cannot be switched here. "Refills left" is not how people buy in India | Doctor, Pharmacy | **Fix** the first, **simplify** the others |
| P97 ⚕ | Slows | **Adding a medicine asks odd questions.** For a blood pressure tablet "In the vagina" is among the ways to take it. The strength is asked again after "40" was typed. Half a tablet cannot be chosen | None | **Simplify.** A tablet starts with "By mouth", the rest under _Other_ |
| P98 ⚕ | Slows | **The first day.** ABHA is the largest key and nobody says what it is. One cannot sign up with a mobile number. Nobody asks for allergies or illnesses, and _Allergies_ in Records takes only a photo | Reception asks for all of it again | **Fix.** Two questions, both can be skipped |
| P99 ⚕ | Slows | **A result is shown, not explained.** "Triglycerides 172, borderline": not what they are, not the value before, and the ring cannot be pressed | Doctor: fewer calls | **Fix.** One sentence by a clinician, and the last value |
| P100 ⚕ | Slows | **Sugar knows only "fasting" and "after a meal".** "Now" and "before bed" are missing, and "fasting" is taken at 3 PM | Doctor reads a wrong trend | **Fix** |
| P101 | Slows | **Body parts.** "Liver segment IV" and "Heart sac" are for a student. The large key is "Talk to a specialist", also for a healthy liver, and leads to strangers. Dr. Rao is not offered | Doctor: could explain with the same picture | **Simplify.** Keep the 3D, put the anatomy under _More_, own doctor first |
| P102 ⚕ | Slows | **The asthma plan is only a file,** "On file". It is needed in the minute when breathing is hard | Doctor writes it | **Later,** but link it from P85 now |
| P103 | Slows | **"One page for your doctor" is hidden** behind a small picture without a word. It is one of the best pages | **Doctor: saves the first minutes of a visit** | **Keep, and move** to the visit, with "Ask about" from the body |
| P104 | Slows | **The insurer wants a prescription that the app already has.** Only photo and file are offered, not Records | Insurer, Owner: claims are paid sooner | **Fix** |
| P105 | Slows | **Family sees, but cannot act.** Mother is in emergency care: no key to call Maple Hospital, and Home says nothing. Raj has 4 tablets left: no key to order | Nurse, Pharmacy | **Later.** The call to the hospital first |
| P106 ⚕ | Slows | **The search does not know common complaints:** "cough and fever", "khansi", "sir dard", "sugar test" find nothing | Reception: people call instead | **Fix** |
| P107 | Slows | **In _To do_ a ticked row jumps,** so a second press at the same place changes another row. No undo | Doctor: a check counts as done | **Fix** |
| P108 | Slows | **28 keys under _Everything in the app_.** Seven of them are on the same page or in the bar (body, doctors, medicines, records, to do, your health, emergency), and a new, empty user gets all 28 | None | **Simplify.** The eight most used, then _All_ |
| P109 | Later | **Small things.** Low sugar is red on Home and amber inside. _Old reports, Your medicines, ABHA card_ on the visit look like keys and are none. The delivery says "2.9 h" and then 3:58 PM, 45 minutes later. Times such as 10:30 AM break into two lines. The note from the clinic is not under _New_. Dr. Desai works at two hospitals. "Reads from my Medical ID" is hard to understand. The liver has a white sliver | None | **Later,** together |

### Complicated, and worth keeping

| What | Why it stays | Helps |
|---|---|---|
| The consent request: what, which dates, how long | It is long, but every line answers a real question, in Hindi too | Doctor, hospital, lawyer |
| Checking a scanned paper: "64 or 84?", "Already in your records?" | It catches wrong numbers before they spread | Doctor, Nurse |
| Consent at the counter, with the name that will be shared | One more page at the desk, but nobody types the name again | Reception |
| The questions for a visit, asked before it | A minute for the patient | Doctor, Nurse |
| Waiting for the bank, "My bank took it" | Nobody pays twice | Reception, Owner |
| _Who looked_, emergency access, nominee | Rarely used, but they earn trust. They can stand deeper | Owner, lawyer |

**Keep as it is, felt good:** the body on Home, doses by time of day, the low sugar page, _Call 112_ in the search, the SOS page, the doctor's note with "What to do" first, "Ask first. It may be taken." for a parent, _Your week_ with one change, the claim with its three steps, and the light look.

### Known points, seen again on build 11

- **Still felt:** P32 (foot check "2 months", "60 days" and "15 months"), P35, P36, P38, P39, P43, P47, P51, P52, P54, P56, P58, P60, P61, P71, P72, P73, P75.
- **Gone, and it feels good:** P28, P48, P49, P53, P63, P67.
- **P78:** liver, lungs and heart opened, the heart twice, without a grey page.

### To decide together

1. **Before anything else:** P80, then the seven ⚕ points P81 to P87. The clinician's answers are needed for P81, P84, P85 and P94.
2. **One source for each fact:** allergies, readings, shares and things to do (P82, P83, P88, P90). It touches the contract, so it is best decided with the findings of the Doctor and the Nurse.
3. **With Reception:** P91 to P93.
4. **Aman:** may the menu on Home shrink to eight keys (P108), and the anatomy move under _More_ (P101)?

### How the third round was checked

Each point was met on the phone. The causes of P80 and P81 and the next visit in the drawing were read in the code. The server is pretended, so P83 shows what the samples send, not what a real clinic would.

**Not checked:** pinching the 3D body, holding SOS, the test alert, calls, real notices, TalkBack, battery and memory, the Hindi by somebody who reads it well, the light look beyond three pages, a real patient, a clinician, a lawyer.

## Where the patient's day breaks

Red: somebody could be harmed, or the task cannot be finished. Amber: it can be done, with a detour or a doubt.

```mermaid
flowchart LR
  subgraph First day
    A[Sign up] --> B[Add a medicine] --> C[See my body]
  end
  subgraph Every day
    D[Take a dose] --> E[Write a reading] --> F[What is to do] --> G[Refill]
  end
  subgraph Something is wrong
    H[Search a symptom] --> I[Book a visit] --> J[At the clinic] --> K[Result comes in]
    L[SOS]
  end
  A:::slow
  B:::bad
  C:::bad
  D:::bad
  E:::bad
  F:::slow
  G:::bad
  H:::bad
  I:::slow
  K:::slow
  classDef bad fill:#f7c9c9,stroke:#b22,color:#000
  classDef slow fill:#fbe6b8,stroke:#a70,color:#000
```

## From each side

| Person | Works well | Breaks |
|---|---|---|
| Takes medicines every day | The ring says what is due, late is red, one press and a check of the amount | P23 to P27, P33 |
| Measures at home | Wrong numbers are refused: 2000, 98.6 as °C, a blood pressure typed the wrong way round | P21, P22 |
| Opens the app for the first time | Six presses and a phone number, no SMS, consent in plain words | P28, P40, P51 |
| Wants a doctor | Registration number, fee and free time before booking, no stars | P30, P38, P52 |
| Is in an emergency | "No help is confirmed. Do not wait, call 112", big red key, works without internet | P30, P39 |
| Is offline | The page says which things still work: Medicines, Medical ID, Call 112 | Three equal lines in a row on Family (P62) |
| Needs large letters | The page grows and nothing overlaps | P59 |
| Reads Hindi | Every key, title and consent | P61 |
| Looks after somebody | Sees only what was allowed, until a date | P37 |

**How many taps, on a phone, from Home**

| Task | Taps | |
|---|---|---|
| Take the dose that is due | 2 | Very good |
| Ask for help | 1, then hold for 3 seconds | Very good |
| Open the newest lab result | 2 | Good |
| Open the 3D body | 2 | Good, once you know where (P49) |
| Write down a sugar reading | 3 and the number | Good |
| Share a result with a doctor | 4 | Good, it has to ask until when |
| Book and pay for a visit | 5 and the UPI app | Good |
| Order what runs low | 6 | One too many: step 1 and 2 could be one page |
| See what is to do | 5 | Too many (P48) |
| Add a medicine | 11 and three fields | Too many (P54) |

**Good, keep it**

- A dose is never assumed. Without a written amount it cannot be logged: "We never assume a dose".
- "Not marked" instead of "missed", and no blame.
- SOS never claims that help is coming. The payment never claims that it is paid: "never charged twice".
- Each consent says who, what, why and until when, in two languages, and can be taken back.
- No target means no colour. No score out of 100.
- Each empty page has one next step.
- The sources of the short reads are real ([checked](#links-numbers-and-sources)).

## Findings

**Level** is the same as in [`AUDIT.md`](AUDIT.md#how-to-read-this): **Stops** means the person cannot finish, or somebody could be harmed. _Slows_ means a workaround or lost trust. _Later_ is nice to have. ⚕ a clinician decides. ⚖ a lawyer decides.

**Seen by:** _ran_, done step by step in the app. _picture_, seen on the screen. _code_, read in the code and not tried.

### Safety

| No. | Level | What the patient meets | Complete when | Seen |
|---|---|---|---|---|
| P21 ⚕ | **Stops** | **Oxygen of 82 % is saved without a word.** No "Is this right?", no 112. Your health then says "Heart, Below target" in amber, and _Breathing_ says nothing. The person in the sample has asthma. Partly known: [`app/OPEN.md`](app/OPEN.md) says that oxygen has no lower end yet | A lower limit set by a clinician opens the same page as a very low sugar. The value stands under _Breathing_ | ran |
| P22 ⚕ ⚖ | **Stops** | **Low sugar. Three faults:** (1) 62 mg/dL is saved with "Below target" only. (2) 45 offers "Measure again", "Message Dr. Rao" and 112, but never says that it is low or what to do now. (3) **The second reading is silent.** After "Measure again", 42 is saved without a question, because it is close to the last one (`isFarOff`, `measures/state.dart:113`). The same with blood pressure: 210/130, then 205/128. The [CDC](https://cdc.gov/diabetes/basics/low-blood-sugar-treatment.html) calls below 70 low: 15 g of sugar, then measure again after 15 minutes. Below 55 is severe. This person uses insulin | A value off the limit opens the page each time. The page says "Low" or "High" and one thing to do now, in words a clinician has approved. A lawyer says whether that makes the app medical software | ran |
| P23 ⚕ | **Stops** | **Allergic to penicillin, and amoxicillin is added in one press.** The warning stands on each step, and the last key is the normal "Add a medicine". Afterwards no list, no page and no dose sheet mentions the allergy (the only use of the words is `rx_new_screen.dart:180`) | The last step asks "You are allergic to penicillin. Add it anyway?" The mark stays on the list, on the page and above "I took it" | ran |
| P24 | **Stops** | **"Order refill" orders more than was asked.** On Metformin it opens a cart with Metformin, Cetirizine and Salbutamol, all ticked, ₹550. Metformin itself says "Already on its way". On a medicine the person added, the cart opens without that medicine and with the other two ticked (`pharmacy_controller.dart:95`) | Only the medicine that was pressed is ticked. What is on its way is not ticked. If it cannot be ordered, the page says why | ran |
| P25 ⚕ | **Stops** | **Running low counts pieces, not days.** Latanoprost has 7 drops, one for each eye each night, which is three and a half days. The alert is at 6 drops, so it is not "running low" and not in "Order 2 refills" | Where the plan is known, the alert is in days. The default is at least the time a pharmacy needs | ran |
| P26 ⚕ | **Stops** | **A made-up count looks like a fact.** A new medicine starts with "You have 30, alert at 7". Whoever presses on, reads "30 capsules left" from then on. A medicine without a count is 30 as well, for example one that came from a clinic (`doses.dart:73`, `medicine_draft.dart:68`) | The field starts empty. Without a count the page says "Not counted", and no alert is promised | ran, code |
| P27 ⚕ | **Stops** | **Extra doses do not count.** Metformin is for two a day. After three by 1:05 PM the page still says "1 of 2 doses taken", and the dose at 8 PM stays due. The only hint is a small line, "You took this at 8:06 AM today". The same page is used for insulin | The page says "3 taken, 2 planned". A dose more than the plan gets its own question, in words a clinician has approved | ran |
| P28 | **Stops** | **A new account shows another person's values.** With the test panel on "a new account", the Body map says "Ask a doctor about Triglycerides", 172, LDL 92, while Records says "Nothing here yet". The body has no answer for a new account (`listBodyParts`, `getBodyPart` in `mock.json`). And whoever signs up in the preview as "Kiran" lands on Aarav's Home: a late Omeprazole, 70 records, blood group O+. Only the pretend server does this, but the planned test with 5 patients uses it | Sign-up leads to an empty account by itself. The Body map then shows the body, "No values yet" and one way to add some | ran |
| P29 ⚕ | Slows | **HbA1c: a test that is at the lab is asked for again.** Lab reports: "A1c (HbA1c), Pending", added on 10 June. To do: "HbA1c blood test, by 21 Jun", not done. Fasting sugar: "HbA1c, was due 13 May". Doctors: "HbA1c is due. See doctors" | One state for one test: due, taken, result in. All four places read it | ran |
| P30 ⚕ | **Stops** | **"Chest pain" finds nothing** in Search, in the doctor search and in Help: "Nothing for chest pain", "No answer found". The same for stroke and piles. "Fever" finds doctors. The chat with a doctor does it right: "Chest pain, breathless, heavy bleeding? Do not wait" | Warning words show "Call 112" and SOS on top, in English and Hindi. Common complaints lead to a kind of doctor. The list comes from a clinician | ran |
| P31 ⚕ ⚖ | **Stops** | **MyFoodCraving gets too much and too little.** It gets two illnesses and all nine medicines, eye drops and skin patch included. It does not get the peanut allergy: "Allergies are not sent. Tell MyFoodCraving." A meal plan without the allergy is not safe. The project's own rule is to send only what the diet needs | Food allergies are sent, or no plan is made without them. Medicines only where the diet depends on them | ran |
| P39 ⚕ | Slows | **Edit Medical ID** says "Shared in every SOS and emergency access". On the page before, each part can be hidden, and emergency access can be off | The line says what is shared now | picture |

### Dates, counts and money

| No. | Level | What the patient meets | Complete when | Seen |
|---|---|---|---|---|
| P32 | Slows | **The foot check is late in three ways.** Its page: "Was due 20 Feb", which is 112 days ago. Morning brief: "60 days late". To do: "2 months late" (`plan_samples.dart:45`) | One date, one unit, counted from the last check | ran |
| P33 ⚕ | Slows | **The ring can never be full.** Cetirizine has no amount, so it cannot be logged. Home still counts it: "2 of 7 doses". It has no reminder and is missing in _Reminders, Medicines_ | What cannot be logged is not counted, and Home says "1 medicine needs its dose" | ran |
| P34 | Slows | **Video visits are off, and the app still speaks of them** (goes on from [A4](AUDIT.md#all-apps)). Help: "How do video visits work? Pick a time, pay in the app", and "A video visit is paid first". Terms and the refund rule name online visits and calls | No page names them while the switch is off | ran |
| P35 | Slows | **Counts do not agree.** ABHA: 6 records linked, and one press further 35 records. Data sources: 3 lab reports, Records has 11. What we keep: 14 medicines, the list has 9. Insurance: ₹1.8 lakh used, one paid claim alone is ₹1.84 lakh | One sheet of sample people that all pages read, as for the staff apps | picture |
| P36 | Slows | **The price changes between two pages.** "Continue, ₹600", then "Pay ₹500". Refill: ₹508, then ₹457. The insurance took something off, and only a small row says so. Lower is nice, but a changed price looks like a mistake | The lower price and "insurance pays ₹100" stand on the first key already | ran |
| P45 ⚕ | Slows | **Sample values a doctor would stumble over.** LDL 92, HDL 64 and triglycerides 172 give a total near 190 and a ratio near 3.0 (Friedewald). The app shows 3.4. Insulin glargine has the "strength" 20 units, which is a dose. Oxygen is 97 and 98 on one page. An adult takes cetirizine as a syrup. HbA1c stands under _Digestion_. Vision is "20/20", in India it is 6/6 | A clinician reads the sample sheet once | picture |
| P47 | Slows | Salbutamol: "No refills left, ask for more". "Order refill" works all the same, and the old prescription goes along | The key says "Ask for a new prescription" | ran |
| P55 | Later | _Your week_ reports changes without meaning: "7 min less" sleep, "79 less" steps | Under a limit it says "About the same" | picture |

### Links and ways

| No. | Level | What the patient meets | Complete when | Seen |
|---|---|---|---|---|
| P37 | Slows | **Ways that end nowhere.** Aanya's shared records are a list nobody can open. Without insurance there is only "Chat with us", no way to add a policy. A visit or record that does not exist says "The fault is on our side". An order that cannot be found keeps the key "Track the order" | Each page has one way on that works | ran |
| P38 | Slows | **"Book the foot check" opens the Doctors tab with nothing chosen.** The check-up is forgotten. Goes on from [P7](AUDIT.md#5-patient-app) | It opens doctors who do foot checks, with the reason filled in | ran |
| P42 | Slows | **One result has two pages.** From Records the lipid panel opens with each value and its range. From ABHA, a notice or the Body map it opens as a plain record. "All tests" in _Lungs_ opens all lab reports, without the spirometry shown above it | One page for a lab result. "All tests" shows those of this organ | ran |
| P43 ⚖ | Slows | **"Share Lipid panel" shares more than the lipid panel:** "Every test report dated 10 Jun 2026". The HbA1c came in on the same day | The title names what is shared, or only that one is shared | picture |
| P46 | Slows | On the ABHA scan, pressing the light and leaving ends in an error in the robot's test. Seen in the earlier audit too, cause still not found. "Point at the ABHA QR code" can be read as one's own card. It is the hospital's code | The light goes off without an error. "Point at the code at the counter" | ran, in a test |
| P44 ⚖ | Slows | **Privacy.** The list of companies still names "Sample SMS", though the app sends none (goes on from [A9](AUDIT.md#all-apps)). The page for a doctor is a link: whoever has it can read it for up to 30 days. Consent to health data can only be withdrawn by deleting the account | The company is gone. The link asks for a code or opens once. A lawyer says whether withdrawing has to be as easy as agreeing | picture |

### Ease of use

| No. | Level | What the patient meets | Complete when | Seen |
|---|---|---|---|---|
| P48 | Slows | **Home hides its best key.** "Take" is a small violet word inside the ring, not a key shape. _To do_ is five presses away, only through the morning brief. _Medicines_ is behind "2 of 7 doses taken" (goes on from [P9](AUDIT.md#5-patient-app)) | "Take" looks like a key. One line on Home says "2 things to do" | picture |
| P49 | Slows | **The best part of the app is hidden.** The Body map opens from Records and from Search, never from Home. Typing "body" in the search of Records finds "Body composition". For a new person, Records has no Body at all | The figure stands on Home | ran |
| P40 | Slows | **"I already have an account" starts a new one in silence** when the address is not known. It opens "Confirm your details, step 1 of 2". And "9876501234" is taken as a full name | "We do not know this address. Create an account?" A name needs letters | ran |
| P41 | Slows | **Two names for one thing:** Appointments, Visits. Spouse, Husband or wife. Sibling, Brother or sister. Type II, Type 2. A1c, HbA1c. Lipid panel, Lipid profile. 60 days, 2 months. Pediatrics, Paediatrician | One word each, as [`app/HINDI.md`](app/HINDI.md) does for Hindi. Indian spelling | picture |
| P50 | Slows | **_You_ has 18 entries.** "Laws and rules we design for" and "For developers, raw record" on consent pages are not for a patient | The first page holds what people use each month. The rest goes under Settings | picture |
| P51 | Slows | **Forms behave in two ways.** Some keys are grey until all is filled in, others are live and then complain. Example values (98765 43210, K7Q2 48) look like filled ones | One way: live key, and the error at the field. Examples say "for example" | picture |
| P52 | Slows | **Rows of doctors say less than before.** P5 added clinic, distance and language. Now a row has the speciality or the distance, the time and the fee. "All 83 doctors" is one long list, and _Clear_ in the filters is live with nothing to clear | The clinic's name is back in the row | picture, code |
| P53 | Slows | **Search does not know the app.** "Reminder", "insurance" and "SOS" find nothing, though these are pages (`hits.dart:61` knows readings, _Your health_ and _Meal plan_) | The pages of _You_ are found too | ran, code |
| P54 | Later | Adding a medicine takes 11 presses and three fields, and there is no "take a photo of the strip" | Photo first, then the person checks each line | ran |

### Look

| No. | Level | What the patient meets | Complete when | Seen |
|---|---|---|---|---|
| P56 | Slows | **The Body map is crowded below and weak from the side.** Three organs are cut by the row of layers at normal size, and hidden on a small phone. From the side the man's fringe stands off his face, his nose is dark red, and the neck ends in a hard edge | The figure gets the full height. "Also ask about" is a sheet to pull up. The side faces are painted again | picture |
| P57 | Slows | **Large empty areas** on Scan, Language, _5 to look at_ and pages with one card. Everything hangs on top, and the lower half is bare | The one thing on the page stands in the middle, or the picture grows | picture |
| P58 | Slows | **One picture for several things.** The running shoe is foot check, moving, steps and walk. The sad face is pain and "badly". The clipboard is reads, reports, papers and lab. A dental X-ray shows a flask | One picture for one thing. First a foot, a tooth and a book | picture |
| P60 | Later | The first page shows an old woman in a wheelchair, though the app is for everybody. Small heads have no face, while the body has a lively one. In dark mode black hair melts into the dark circle | Somebody of any age on the first page. A light edge around heads in dark mode. _A matter of taste, for Aman_ | picture |
| P62 | Slows | Small marks: "Not checked by a doctor" touches the circle on a read. Family offline has the same line three times. "Paid" and "Insurer is checking the payment" stand twice on a claim. The profile of a doctor says "3.4 km" twice | Each is said once, with room around it | picture |

### Access and language

| No. | Level | What the patient meets | Complete when | Seen |
|---|---|---|---|---|
| P59 | Slows | **Large letters and small phones.** With letters at 1.5 the words in the ring get smaller, not larger. At 320 wide, words break in the middle: "Omeprazol-e", "Prescriptio-n". On four pages with a fixed key at the bottom it hides choices, such as how long to share | The ring grows with the letters, or the text moves below it. Long names shrink before they break. The list scrolls free of the key | picture |
| P61 ⚕ | Slows | **Hindi stops where it matters most.** "Go to a hospital if you have chest pain" in the doctor's note stays English. So do the to-do lines, the names of illnesses and "Your AI assistant". The six reads are English only, which is [known](app/OPEN.md) | The safety lines and to-do lines are in Hindi first | picture |

## What would make it impressive

No more words, only better use of what is there. In this order:

1. **Put the figure on Home**, where _Your health_ is now: the person's own 3D body, with a small dot where something needs a look. One press opens the map.
2. **Give the Body map the whole page.** Lists come up when pulled. The head from the side needs new paint.
3. **Show what the person just did.** After saving a reading the app goes back to a list. Open the chart instead, and let the new dot land on it. The ring on Home already does this well.
4. **Fill the lower half** of the pages with one card: larger picture, in the middle.
5. **Own pictures for the eight most used things**: a foot, a tooth, a book, a lab sheet, pain, sleep badly, walk, steps. Each clear at once.

## Each screen

**Good:** no finding of its own. _See_ means that it works, with the points named.

| Screens | The patient comes to | Result |
|---|---|---|
| `splash`, `language`, `confirm` | start | Good: six presses, no SMS. See P40, P60 |
| `code`, `codeFound` | bring a prescription from a clinic | Good. See P26 for the count |
| `home`, `notifications`, `activity` | see what matters now | One thing first. See P33, P48 |
| `search` | find anything | See P30, P53 |
| `rx`, `rxDetail` | take medicines right | See P23 to P27, P47 |
| `rxNew` | add one | See P23, P26, P54 |
| `reminders` | be reminded | Good on the screen, nothing rings yet ([known](app/OPEN.md)). See P33 |
| `ehr`, `recGroup`, `catDetail`, `upload` | find a paper | Good. See P35, P58 |
| `labDetail` | understand a result | Very good: the lab's own range, one value to look at. See P45 |
| `recordDetail` | read what the doctor wrote | Good: what to do comes first. See P42, P61 |
| `share` | show a doctor one thing | Good. See P43, P59 |
| `anatomy`, `organ` | see the own body | The best part. See P28, P49, P56 |
| `doctors`, `specialties`, `specialtyDocs`, `docResults` | find a doctor | Good. See P30, P38, P52 |
| `docProfile`, `pcpPicker` | trust a doctor | Good: registration number and when it was checked |
| `chat` | ask the doctor | Good: says when an answer comes, and what not to wait for |
| `booking`, `payment`, `bookingDone` | book | Good: a full day is marked, the reason can be given. See P36 |
| `appointments`, `apptDetail`, `queue` | get ready, and wait | Very good: address, number, when to come, who is before me. See P37 |
| `video` | see the doctor | Switched off. Opened by its address it says "This visit is over". See P34 |
| `pharmacy`, `refillCart`, `pharmacyPick`, `pharmacyCheckout` | get medicines | Good prices and choice. See P24, P36, P47 |
| `orders`, `orderDone`, `orderTrack` | know where it is | Good. See P37 |
| `insurance`, `claims` | use the insurance | Good, PM-JAY beside the private one. See P35, P37, P62 |
| `track`, `trackTopic`, `measure` | follow the health | Good: no target, no colour. See P21, P22, P32, P57 |
| `trackPlan`, `sources` | choose what to follow | Good. See P35 |
| `todo`, `brief`, `briefAsk`, `weekly` | know the next step | Good pages, hard to find. See P29, P32, P48, P55 |
| `doctorView` | one page for the doctor | Good. See P44 |
| `research`, `researchDetail` | learn | Good: asks first, real sources. See P61, P62 |
| `sos`, `sosPending`, `sosActive` | get help | Very good. Call 112 is always the largest key |
| `incidents`, `incidentDetail`, `emergencyAuth` | see what happened | Good |
| `contacts`, `addContact` | be ready | Good. See P41 |
| `medical`, `editMedical` | tell helpers what matters | See P39 |
| `family`, `inviteCarer`, `carer`, `careInvite` | let somebody look after me | Good: nothing shows before the sender confirms who it is. See P59, P62 |
| `caredPerson`, `familyMember`, `sharedRecords` | look after somebody | Good. See P37 |
| `abhaHub`, `abhaCreate`, `abhaCard`, `abhaProfile` | have an ABHA | Good, Hindi on each page. See P35 |
| `abhaScan` | check in at a counter | See P46, P57 |
| `abhaRecords`, `abhaFacilities`, `abhaDependents`, `abhaEmergency` | join up records | Good. See P42, P57 |
| `abhaConsent`, `abhaConsentReq`, `abhaConsentDetail`, `consentArtefact` | decide who sees what | Good. See P50, P59 |
| `privacy`, `accessLog`, `aiAccess`, `dataRights` | stay in charge | Good: who looked, and when. See P35 |
| `privacyNotice`, `compliance`, `grievance` | know the rules | Good. See P12, P34, P44 |
| `profile`, `account`, `notifPrefs`, `onPhone` | change settings | See P50 |
| `helpCenter`, `supportChat` | get help | Good: answers open in place. See P30, P34 |
| `dietSheet` | get a meal plan | See P31 |

## Access

| Checked | Result |
|---|---|
| Contrast | Passes. The project's tests hold each text colour at 4.5 to 1 or more, in light and dark |
| Touch size | Passes. The project's tests ask for 48 by 48 |
| Names for a screen reader | Each key the robot pressed has a name. After "Show the other figure" it is not said which figure is shown now |
| Typing with screen-reader mode on, in a browser | Works now. This was [A10](AUDIT.md#all-apps). A real screen reader was not tried |
| Large letters, small phone | Does not pass, see P59 |
| Less motion | The body and the pages follow the setting (_code_) |
| Dark mode | Complete on all 101 screens |

## Links, numbers and sources

| Checked | Result |
|---|---|
| 112 and 108 | Right as far as I know: 112 for every emergency, 108 for an ambulance in most states. Not looked up again |
| ABDM helpline 14477 | Right, [named by ABDM](https://doctorsbx.abdm.gov.in/contactus) |
| `nmc.org.in` | Opens, and leads to the register of doctors |
| `abha.abdm.gov.in` | Could not be opened from here. Try it on the phone |
| 13 sources behind the six reads | All real. 12 are in PubMed under the DOI the app links, and their numbers agree with the abstracts. The [WHO guideline](https://www.who.int/publications/i/item/9789240105591) opens |
| All other addresses | `example.com` stand-ins: files, payments, invitations. They cannot open before there is a real server |

<details>
<summary>The 12 papers</summary>

Looked up in PubMed on 1 January 2027: [walk after meals](https://doi.org/10.1007/s40279-022-01808-7), [yoga and walking](https://doi.org/10.15605/jafes.038.02.20), [salt, review](https://doi.org/10.1111/jch.14562), [salt, India](https://doi.org/10.1093/ajcn/nqab054), [salt, China](https://doi.org/10.1056/NEJMoa2105675), [remission](https://doi.org/10.2337/dc25-0562), [diets](https://doi.org/10.1007/s00125-021-05577-2), [South Asians](https://doi.org/10.1111/jhn.13279), [blood pressure at home](https://doi.org/10.1371/journal.pmed.1002389), [breathing](https://doi.org/10.1002/14651858.CD001277.pub4), [yoga, 28 trials](https://doi.org/10.3389/fendo.2026.1889124), [yoga, 14 trials](https://doi.org/10.2174/0115733998383494250827215758). Compared with the abstracts, not with the full papers. No clinician has read the six reads ⚕.

</details>

## The earlier points, looked at again

What each number means stands in [`AUDIT.md`](AUDIT.md#5-patient-app).

| No. | Now |
|---|---|
| P1, P18 | **Hold.** No page is about anybody but the user. Others stand only under _Family_ |
| P2, P3, P4 | **Hold.** The note is there, the visit has address, number and queue, and the reason can be given |
| P5 | **In part.** The city is there. Clinic and language are gone from the rows again (P52) |
| P6, P8 | **Hold.** No fee on top, no stars. The price still changes, downwards (P36) |
| P7, P14 | Later, as decided. P38 is a small step for P7 |
| P9 | **Answered.** Medicines are not in the bar, but one press from Home since P48 |
| P10, P13, P15, P16, P17, P19 | **Hold** |
| P11 | **In part.** Neighbour and friend are there, but the words differ from page to page (P41) |
| P12 | **In part.** The topics have answers, two of them about video (P34). The Grievance Officer is still "To be added" ⚖ |
| P20 | **Holds.** Nothing is shown before the sender has confirmed who accepted |
| A1, A2, A12 | **Hold** for the patient app |
| A4, A8, A9 | **In part:** video in the help (P34), Pediatrics, Orthopedics and "ER" (P41), one SMS company in the list (P44) |
| A10 | Typing works in Chromium. A real screen reader is still to be tried |
| A11 | **Open.** Nobody who reads Hindi has checked it (P61) |

## For people to decide

- **Clinician ⚕:** limits and words for dangerous readings (P21, P22), allergy and extra doses (P23, P27), when a medicine is running low (P25), the list of warning words (P30), the sample values (P45).
- **Lawyer ⚖:** whether "Low, take sugar now" makes the app medical software (P22), what may go to MyFoodCraving (P31), the open link and withdrawing consent (P44), sharing by day (P43).
- **Aman:** ~~whether the visit becomes one place, _Your visits_ (P63 to P66)~~, decided on 2 January 2027: yes. ~~whether the 3D figure goes on Home (P49)~~, decided on 1 January 2027: yes. Whose picture is on the first page (P60). Name of the Grievance Officer (P12).

## How this was checked

| Step | Result |
|---|---|
| A robot opened all 101 screens on a phone, 412 wide, and pressed each key two levels deep | 1,895 presses, no crash, no wrong page |
| All 101 screens as pictures in nine states: light, full length, dark, new account, offline, server failing, letters at 1.5, 320 wide, Hindi | Looked at all in light, and nearly all in dark, new account, offline, large, small and Hindi. Of the failing state the first 24 |
| 50 tasks with typing: sign up, add a medicine, odd readings, refill, book and pay, SOS, invite, search | Marked **ran** |
| The real web build in Chromium: sign-up, 3D body, payment, SOS | Works, no error in the console. The pictures of the body come from a browser without a graphics chip |
| The project's own patient tests, once | All 932 pass. None of them catches P21 to P31 |
| Outside facts, 1 January 2027 | Linked where used |

**Not checked:** a real phone, a screen reader, speed, the Hindi by somebody who reads it well, real patients, a clinician, a lawyer.

**Pretend, and not counted as a fault:** sign-in, calls, camera, files, payments, notifications and the server. Data is gone after a restart. They are listed in [`app/OPEN.md`](app/OPEN.md).
