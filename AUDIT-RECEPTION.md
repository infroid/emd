# Audit of EMD Reception

_1 January 2027. Build 8, code state `cea67dd` ([PR #23](https://github.com/infroid/emd/pull/23)). Everybody in this text is made up. The findings describe that build. The 16 that stop the work or could harm are fixed since, and R24 and R60 with them: see [What is fixed](#what-is-fixed)._

**Who it is for:** Sana at the desk of a clinic with three doctors, the reception of a hospital, the billing desk, the pharmacist. One app, four places of work, 49 screens.

## Short answer

- **Nothing crashes and no button is dead.** 1,879 presses on 46 screens, and the sign-in pages by hand.
- **It looks calm and made by one hand.** The queue on a computer is the best screen of the app.
- **It is not ready for a real desk.** A normal visit goes well. What goes wrong is the second step: somebody leaves without paying, the day closes too early, a batch runs out, a name has to stay private.
- **56 findings:** 16 stop the work or could harm somebody, 37 slow it down, 3 can wait. Of the 17 earlier points for Reception, 8 hold, 8 hold in part and 1 is open again ([below](#the-earlier-points-looked-at-again)).

**Fix these ten first.** They are in the order of harm, not of work.

| | What happens today | No. |
|---|---|---|
| 1 | The pharmacy says "No known allergies" with a tick for somebody who was never asked ⚕ | R18 |
| 2 | "Dinesh feels worse" looks like a cancelled visit, and the desk finds him last in the call list ⚕ | R19 |
| 3 | The next walk-in can open with another patient already chosen ⚕ | R21 |
| 4 | "Lock this screen" opens again with Back, without a PIN | R20 |
| 5 | "Private" as a reason still shows the name in the queue | R23 |
| 6 | Whoever leaves without paying is gone from the list, only the sum stays | R28 |
| 7 | 30 tablets go out, the stock falls by 15, and all 30 carry a batch that had 15 ⚕ | R40 |
| 8 | The H1 register asks for the wrong address ⚖ | R42 |
| 9 | After "Papers later" the relative, the phone and the police case are empty again ⚖ | R49 |
| 10 | "Call A12", the most used button, lies under the bar on a phone | R60 |

## What is fixed

State of 1 January 2027, on sample data. Each line has a test that failed before the fix. What only a real server can do, and what a clinician or a lawyer has to say, is in [`app/OPEN.md`](app/OPEN.md).

| No. | Now | Test |
|---|---|---|
| R18 ⚕ | Three answers: none, to what, not asked. "Not asked" stops "Hand over". The answer comes from the one record of the patient, and goes back into it | `pharmacy_test` |
| R19 ⚕ | Red and on top of the notices and the calls, with the 112 sign. The doctor has the call at once | `reception_test` |
| R20 | The lock has no Back and no way round. Five wrong tries, then 30 seconds. The field takes digits at once | `reception_test` |
| R21 ⚕ | "Add a walk-in" opens with nobody, unless it is opened from a patient | `reception_test` |
| R22 | "In the queue, A15", and that token opens. No second one for the same doctor | `reception_test` |
| R23 | "Private visit", without name and reason | `reception_test` |
| R24 ⚕ | The allergy is red, on top and as big as the name. "Interactions not checked" stands where the question was | `pharmacy_test` |
| R28 | Whoever owes stays under "Still due" in the queue, and "Still due" of the day end lists the names | `reception_test` |
| R29 | The bill, the papers and the way home belong to the patient and go along to another bed | `admission_test`, `move_bed_test` |
| R39 ⚖ | A numbered bill with seller, licence, batch and expiry. It can be found and shown again | `pharmacy_test` |
| R40 ⚕ | One scan for each batch. The bill and the stock show each of them | `pharmacy_test` |
| R41 ⚖ | What goes to a ward leaves the stock and stands in the H1 register | `pharmacy_test` |
| R42 ⚖ | The register asks for the address of the doctor | `pharmacy_test` |
| R43 | The count is blind, kept line by line, and changes the stock | `pharmacy_test` |
| R44 | A packed refill waits at the counter: paid, handed over, in the stock and the register | `pharmacy_test` |
| R49 ⚖ | Relative, phone, ID card and police case stay when the papers come later, and stand with the stay | `admission_test` |
| R60 | "Call A12" stays above the menu and is the violet key | `reception_test` |
| R64 | Calls, tokens and cash go on. The app counts what still has to be sent, and nobody signs out before. UPI, card, bookings and "Unwell now" need the internet and say so | `without_internet_test` |

Still open from this audit: 35 that slow the work down and 3 that can wait. First among them: R25, "Move up" because somebody feels unwell should tell the doctor as well ⚕.

## Where the day breaks

Red: the job cannot be finished, or somebody could be harmed. Amber: it can be done, with a detour or a doubt.

```mermaid
flowchart LR
  subgraph Clinic
    A[Find or add] --> B[Token] --> C[Wait] --> D[Call in] --> E[Fee] --> F[Receipt] --> G[Day end]
  end
  subgraph Hospital
    H[Bed asked] --> I[Give a bed] --> J[Family, papers] --> K[Stay] --> L[Final bill] --> M[Claim]
  end
  subgraph Pharmacy
    N[Prescription] --> O[Check allergy] --> P[Scan] --> Q[Pay] --> S[Stock, register]
    T[Refill] --> U[Packed]
  end
  A:::bad
  B:::bad
  C:::slow
  D:::slow
  E:::bad
  F:::slow
  G:::slow
  J:::bad
  L:::bad
  O:::bad
  Q:::bad
  S:::bad
  U:::bad
  classDef bad fill:#f7c9c9,stroke:#b22,color:#000
  classDef slow fill:#fbe6b8,stroke:#a70,color:#000
```

## From each side

The marks out of 5 are my own judgement, to show where to look first. They are not a measurement.

| Side | Mark | Why |
|---|---|---|
| First look | 4 | One material, one violet, own 3D pictures, big numbers. Light and dark both hold |
| Look on a phone | 4 | Calm and tidy. Many pages look alike, and a picture often pushes the form down (R72) |
| Look on a computer | 3 | Queue, bills, stays, claims and register use the width. Ten other pages are a phone column in an empty window (R70) |
| Ease of use | 3 | One call button for each room is right. The two other daily jobs hide behind "More" (R61) |
| Numbers that agree | 2 | Money, waiting times, free times and names differ from page to page (R32, R53, R54, R67) |
| Logic after the first step | 2 | Undo, second time, closed day, empty batch |
| Buttons and links | 4 | None dead. Some notices lead to a page without the person (R67) |
| Safety and privacy | 2 | R18 to R27 |
| Law ⚖ | 2 | Register, bill of the pharmacy, receipts (R36, R39, R41, R42) |
| Access | 4 | Contrast, size of keys and names for a screen reader are good. Large letters break big sums (R71) |
| Words | 4 | Short and plain. Help speaks of buttons that do not exist (R65) |
| No internet, first day | 2 | Without internet the desk can look, but not work (R64) |

**How many taps, on a phone**

| Job | Taps | Could be |
|---|---|---|
| Call the next one | 1, after scrolling down | 1, always in reach |
| Token for a known patient | 6 and the number | 5: the button out of "More" |
| Take a fee by UPI | 3 | 3 |
| Find somebody | 3 and the name | 2: the search on top |
| Give medicines, one scan | 4 | 4 |

**Good, keep it**

- One queue for each room, and one button that calls the next number on the phone, the TV and aloud.
- "Unwell now" in one press, with 112 beside it. The TV shows numbers, never names.
- Change for cash is worked out. Cash is counted before the list shows its sum.
- Claims sorted by "We act" and "They act". The bar that shows how much of an approval is used.
- A gap in the register opens and can be filled. A refund needs a second person.
- The desk is told "Give no advice yourself" when a patient feels worse.

## Findings

Levels as in [`AUDIT.md`](AUDIT.md#how-to-read-this): **Stops**, the job cannot be finished or somebody could be harmed. **Slows**, it works with a detour or costs trust. **Later**, nice to have. ⚕ a clinician decides, ⚖ a lawyer decides. The numbers go on from R17 there, so each number means one thing only.

**Seen by:** _ran_, done step by step in the app. _picture_, seen on the screen. _code_, read in the code and not tried.

### Patients: safety, right person, privacy

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| R18 | **Stops** ⚕ | Give medicines | A paper prescription asks name, age and doctor, never allergies. The next page says **"No known allergies"** with a tick. Empty and "none" are the same value in [`dispense_view.dart`](app/apps/provider/lib/features/pharmacy/widgets/dispense_view.dart) | Three answers: none, to what, not asked. "Not asked" stops "Hand over" until somebody asks. The words exist already ("Allergies not recorded") | ran |
| R19 | **Stops** ⚕ | Notices, Calls | "Dinesh Lokhande feels worse", 55 minutes old, looks the same as "Farah Khan cancelled" above it. It opens the call list with somebody else on top. Dinesh is last there, as "Question on day 3". The doctor hears it only after the desk has called and pressed "Worse" | On top and red, opens Dinesh, and the doctor is told when the patient says it | ran |
| R20 | **Stops** | Lock this screen | **Back opens the locked screen** without a PIN ([`st_pin_screen.dart`](app/apps/provider/lib/features/entry/st_pin_screen.dart)). Six wrong PINs in a row change nothing. The field waits for a tap before it takes a digit | No Back. A pause after five wrong tries. Ready to type at once | ran |
| R21 | **Stops** ⚕ | Add a walk-in | Open Rohan Kadam, press "Give a token", go back. The next "Add a walk-in" opens with **Rohan already chosen**. A token, a fee and a visit can land on the wrong person | Forget the person when the page is left | ran |
| R22 | **Stops** | Add a walk-in | Sushma Kadam waits as A15 and can get A16 as well: twice in the queue, two fees. Nothing says "already here" | "In the queue as A15", and that token opens | ran |
| R23 | **Stops** | Add a walk-in, Queue | The reason "Private" shows **"Sushma Kadam, Walk-in, Private"** in the queue. Only the built-in sample B9 hides the name | "Private visit", as for B9 | ran |
| R24 | Slows ⚕ | Give medicines | "Sulfa allergy" is a small grey line. "Do they fit together?" is a question that nobody answers and that cannot be pressed, and "Hand over" works all the same | The allergy large and red, on top. "Not checked: whether these go together", until a real check exists | picture |
| R25 | Slows ⚕ | Queue, a patient | "Move up", "Feels unwell" puts somebody first but tells nobody, and the row does not say why. "Unwell now" tells doctor and nurse. The reason is dropped, yet the message says "Saved in the log" | "Feels unwell" does the same as "Unwell now". Keep the reason | ran, code |
| R26 | Slows | Find a patient | Four digits such as 9000 list all 16 patients with their tokens, because digits match anywhere in a number | The last four digits, or six and more | ran |
| R27 | Slows | Every phone field | A number with 13 digits is taken and gets a token. Nobody can call it | Ten digits, said at once | ran |

### Money

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| R28 | **Stops** | Queue, Day end | Farhan (₹500 due) is called in and the next one after him. He is gone from the queue, and Day end still says ₹1,700 due. "Still due" opens the queue, **where he is not** | "Still due" opens a list of names with a key to take it. Somebody who owes stays in sight | ran |
| R29 | **Stops** | Stay, hospital | Move Arun Tambe from bed 318 to another bed: **"Make the final bill" is gone** and "Ask the insurer for more" stands there. That he goes home hangs on the number of the bed | It belongs to the patient | ran |
| R30 | Slows | Day end | The day closes while three people wait and money is due. A fee after that is taken without a word and shows only once the day is opened again. Opening asks no reason | "3 still wait, ₹1,700 due" before closing. A late fee opens the day by itself, with a reason | ran |
| R31 | Slows | Day end, cash | Count ₹5,000, the page says "The list says ₹5,200". Count again, type ₹5,200: "Right", and **no trace of the gap**. Leaving the page loses the count. The sheet has no coins | Keep the first count beside the second. Keep it while the page is left. One line for coins | ran |
| R32 | Slows | Hospital: Bills, Day end, Queue | Three truths. Bills: ₹3,800 "taken today", and ₹600 of that was paid yesterday. Day end: ₹69,950. Fees due in the queue (₹1,700) are in neither "still due" (₹1,585) | One book, one sum, and each number opens its list | ran |
| R33 | Slows | Bill | 10% off a bill that is paid: total ₹1,080, paid ₹1,200, and the word "Paid". The **₹120 that the patient gets back** stands nowhere | "₹120 to give back", with the key for it | ran |
| R34 | Slows | Fee | The owner's price list says "Follow-up in 7 days, ₹0". Ramesh was here three days ago, comes for a follow-up and pays ₹500. The desk's own list does not show that line | The fee follows the price list, and the desk sees why | ran |
| R35 | Slows | Fee, hospital | More than 10% off needs the owner's yes. In a hospital that yes looks for a _bill_ with the number of the _token_ ([`owner_asks.dart`](app/apps/provider/lib/shared/owner_asks.dart)), so nothing changes | Send it to the token | code |
| R36 | Slows ⚖ | Receipt | No number, no date, no address, no registration number of the doctor. An employer or insurer may not take it | A numbered receipt with these four | picture |
| R37 | Slows | Bill 4127 | "Discount, 10%" is ₹165 on lines of ₹1,980. It is right, medicines are left out, but the page does not say so | "10% of ₹1,650, without medicines" | picture |
| R38 | Later ⚖ | Pay | Nothing warns at ₹2,00,000 in cash. The law forbids most receivers to take that much from one person in a day, in one transaction or for one event ([Income-tax Act 2025, section 186](https://www.incometaxindia.gov.in/w/section-186-41)). One stay here stands at ₹1,93,200 | Say it, and offer UPI, card or transfer | code |

### Pharmacy

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| R39 | **Stops** ⚖ | Sale, Give medicines | After paying, the page closes or says "Handed over". **There is no bill.** Retail supply of a medicine has to be made against a cash or credit memo ([Drugs Rules, rule 65](https://future.indiankanoon.org/doc/147665881/)) | A numbered bill with name, batch, expiry and sum. Print it or show it | ran |
| R40 | **Stops** ⚕ | Give medicines, Stock | 30 Telmisartan are scanned as batch TL4409, which has 15. The patient pays for 30. The shelf falls from 90 to 75, and the count of TL5120 stays. When a batch is called back, nobody knows who has it | Scan goes on to the next batch. The bill and the stock show both | ran |
| R41 | **Stops** ⚖ | From the wards | Sending takes nothing off the stock and writes no register line. Midazolam is one of the samples and stands in [Schedule H1](https://medindia.net/patientinfo/drugs-and-cosmetics-rules-schedule-h-schedule-h1-drugs.htm) | Same way as the counter: batch, stock, register. Whether a ward counts as a supply is for the lawyer | ran, code |
| R42 | **Stops** ⚖ | H1 register | The app asks for the **address of the patient**. The [rule](https://future.indiankanoon.org/doc/147665881/) and the [government's form](https://www.nhsrcindia.org/sites/default/files/2021-07/Attachment%20A%2C%20Schedule%20H1%20register%20and%20NDPS%20Forms.pdf) ask for the name and address of the **doctor**, and there is no place for it | Address of the prescriber. Known for the own doctors, asked for on a paper | ran |
| R43 | **Stops** | Count a shelf | After 12 counts it says "The shelf is counted". The numbers and reasons are thrown away, the stock stays as it was ([`pm_count_screen.dart`](app/apps/provider/lib/features/pharmacy/pm_count_screen.dart)). The number of the book shows after the first digit, so the count is not blind | Save each line. Show the book after "Next" | ran, code |
| R44 | **Stops** | Refills | It ends at "Packed, patient told". Nobody can hand it over, take the money, or write stock and register | The packed bag joins the counter | ran |
| R45 | Slows | Paper prescription | A medicine that is not on the shelf cannot be written down. So a paper with three medicines becomes one with two | Write it, mark it "not here" | ran |
| R46 | Slows ⚕ | Give medicines | "Another brand, the doctor says yes first" changes nothing: the line does not wait, and the bag can go. "Has it at home" cannot be taken back | The line waits for the yes. One tap takes it back | ran |
| R47 | Slows | Stock | "Order 3 medicines" says "420 on the way" at once. There is no supplier, no list to send, no way back | "On the list", then "ordered", then "here" | ran |
| R48 | Slows | Sale, bar | Paracetamol counts single tablets, so a strip of 15 is 15 taps. The pharmacy takes cash, but has no day end of its own | Strips and tablets. The drawer counted here too | ran |

### Queue, bookings, calls, beds

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| R49 | **Stops** ⚖ | Admit to a bed, step 2 | Type the relative and the phone, press "Papers later", open it again: **all empty**. The tick for the ID card and the police case are lost too | Keep each answer as it is given | ran |
| R50 | Slows | Running late | All 8 people get the same "new time", near 1:20 PM. It is a fixed 12:55 plus the delay. "Still to come, 5" is the number of free places plus two ([`fd_late_screen.dart`](app/apps/provider/lib/features/desk/fd_late_screen.dart)) | Each one their own time, and a real count | ran, code |
| R51 | Slows | Calls | Dr. Sheikh is set to "On time". The desk still has to say "The doctor is 25 minutes late" | The sentence follows the queue. The call goes once the doctor is on time | ran |
| R52 | Slows | A patient, Bookings | Ramesh gets a new phone number, and **his booking for tomorrow is gone** from his page. A second one can be made ([R8](AUDIT.md#2-reception-app) is open again) | The booking belongs to the person, not to the digits | ran |
| R53 | Slows | Queue, Bookings | Two lists of today. A visit booked for 5:30 PM today is not in the queue, and A15 from the queue is not in the bookings. "4 free" in one, "3 free" in the other | One list of the day | ran |
| R54 | Slows | Token, walk-in | 30 minutes before the token is given, 32 after. Vikas, who sits with the doctor, reads "About 32 minutes" | One sum. "Inside now" for him | ran |
| R55 | Slows | Queue | "Not there" on somebody who was never called writes "Called twice, not there" | Count the calls | ran |
| R56 | Slows | Cancel a visit | Two buttons side by side: **"Cancel visit" and "Cancel"**. In the queue "the owner is asked" for the fee, in bookings "a paid fee goes back" | "Cancel the visit" and "Keep it". One rule for the fee | ran |
| R57 | Slows | Home visits | A visit given to the wrong nurse cannot be taken back. The names under "On the road" do not open, and the board shows no number to call | A name opens their visits: move, call | ran, code |
| R58 | Slows | My week | Sana's shift at the desk is offered to six people from the wards, to nobody from a desk | People with the same job | ran |
| R59 | Slows ⚕ | Another bed | Maternity beds are offered to a man of 58 | Only wards that fit | ran |

### Ease of use

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| R60 | Slows | Queue, phone | With four people in the list, **"Call A12" lies under the bar** on a phone of 390 x 844. Each call needs a scroll. It is grey, while "Print" and "Done" elsewhere are violet | It stays above the bar, and it is the violet one | picture |
| R61 | Slows | Queue, phone | "Find a patient" and "Add a walk-in" are behind "More". The pharmacy hides five jobs there, the wards among them. Help says "on top of the queue" | Search and a plus in the head. Only rare things in "More" | ran |
| R62 | Slows | Queue, phone | The bar has no numbers. On a computer it says 8 waiting, 22 seen, ₹1,700 due. No row says how long somebody has waited. Meena's 12:50 is past, and nothing shows it | "3 wait, 1 inside", and minutes in each row, amber when late | picture |
| R63 | Slows | First day | The empty queue says "No one is waiting" and has one dead button, "No one to call" | "Add a walk-in" as the one button | picture |
| R64 | **Stops** | No internet | A page that was open stays readable. But nobody can be called, no token given, no fee taken, and every page that was not opened before is empty. Help says "Nothing is saved without internet". The desk of a full clinic stands still | All lists of today are kept on the device. Calls, tokens and cash can be written and are sent later | ran |
| R65 | Slows | Help | It names things that are not there: "then Late", "Copy of the record" (it is "Record copy"), "Change place" (it is "Where I work"), "The patient has to say yes" (nobody asks) | The same words as the buttons, and a tap that goes there. The missing yes is a question for the lawyer ⚖ | ran |
| R66 | Slows | Waiting-room TV | On a computer it keeps the desk's side menu with "Day end". On a phone there is no way back on the page. In the hospital it says "Asha Clinic". When it fails, the wall shows "Try again". "Room 1" is smaller and lower than "Room 2" | A full screen of its own that loads again by itself | ran, picture |
| R67 | Slows | Notices, samples | "Farah Khan cancelled" opens a day without her. The insurer asks about Leela _Kulkarni_, the claim is Leela _Pawar_. Joel _Fernandes_ drives, Joel _Mathew_ has the shift. A first visit in the hospital is ₹500 in the queue and ₹600 on its price list ([A6](AUDIT.md#all-apps) is open again) | One list of sample people and prices, and a test that checks it | ran |

### Look

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| R68 | Slows | Fee, Receipt | In the light look **the big ₹500 fades away at its foot**: the light edge of the card below lies over it | More room between them | picture |
| R69 | Slows | Whole app | Most pages have the same build: a title, a picture, a white card with rows. Little of it shows a day at a glance, so nothing says "wow" after the first page | See "What would make it impressive" | picture |
| R70 | Slows | Computer, 1280 wide | Token, fee, receipt, patient, find, day end of the clinic, running late, bed, admission and give medicines are a phone column. Half of the window is empty | The list on the left, the open thing on the right, as in Bills | picture |
| R71 | Slows | Day end, small phone, letters at 200% | ₹14,700 breaks into "₹14,7" and "00". The labels in the bar stop growing at 120% | A sum shrinks, it never breaks | picture |
| R72 | Later | Several | A picture of about 100 pixels stands above the first field (walk-in, new bill, paper, count), so "Give a token" is below the fold. An empty card shows as a white stripe (day end, first day). Two columns begin at different heights (home visits, paper). A row jumps when "+" is pressed (sale). The picture for a paper prescription is a bar chart | Small repairs, one round | picture |
| R73 | Later | Computer | No keys: Enter for the next call, "/" for the search, digits for the cash ([R17](AUDIT.md#2-reception-app)) | Three keys are enough | code |

## What would make it impressive

The material is good enough. What is missing is _life_ and _one strong number_ on each first page. In this order:

1. **The head of the queue shows the day.** A ring for each room: who is inside, how many wait, the longest wait in minutes. It answers the one question that everybody asks at a desk.
2. **The call is a moment.** The number lifts out of the row, grows, and flies to the TV, in half a second. It is the one action that is done 60 times a day.
3. **The token looks like a ticket.** A torn edge, the number large, the wait as a ring that runs down. Today half of that page is empty.
4. **Day end is one picture.** UPI, cash, card and "still due" as one bar with its parts, the drawer beside it. It turns green when the count is right.
5. **A stay is a line in time.** Admitted, operation, today, going home, with the approved sum above it. Now it is a list of five amounts.

Each of these replaces something that is there, so no page gets fuller. Movement stays off for people who have switched it off.

## Each screen

"Good" means that nothing was found beside the general points (R64, R69, R70, R72, R73).

| Place | Screens | Result |
|---|---|---|
| Door | `stSignIn`, `stInvite`, `stWhich` | Good |
| | `stCode` | Good. The pretend code is not checked in a walk |
| | `stPin` | R20 |
| Desk | `fdToday` | R22, R23, R25, R28, R55, R60, R61, R62, R63 |
| | `fdWalkIn` | R21, R22, R23, R27, R34, R54 |
| | `fdToken`, `fdBooked` | R54. The codes lead to an example address that does not exist, and their ends can be guessed (`A15`) |
| | `fdFind`, `fdPerson` | R26, R52 |
| | `fdFee`, `fdReceipt` | R34, R35, R36, R68 |
| | `fdWeek` | R53, R56 |
| | `fdCalls`, `fdLate` | R19, R50, R51 |
| | `fdClose` | R28, R30, R31, R71 |
| | `fdTv` | R66 |
| | `hvBoard`, `hvNew` | R57, R27 |
| Hospital | `fdMore` | Good, and the clearest menu of the app |
| | `fdAdmit`, `fdAdmitForm` | R49, R59 |
| Billing | `blBills`, `blNew`, `blBill` | R32, R33, R37 |
| | `blStays`, `blStay` | R29, R38, R59 |
| | `blClaims`, `blClaim` | Good. R67 for the name |
| | `blDay` | R30, R31, R32 |
| Pharmacy | `pmQueue` | R48, R61 |
| | `pmDispense`, `pmPaper` | R18, R24, R39, R40, R42, R45, R46 |
| | `pmSale` | R39, R48 |
| | `pmRefills` | R44 |
| | `pmStock`, `pmItem`, `pmCount` | R40, R43, R47 |
| | `pmRegister` | R42 |
| | `pmWard` | R41 |
| Me | `stMe`, `stOwn`, `stWrong`, `stNoticesSet` | Good |
| | `stHelp`, `stNotices`, `stWeek` | R65, R19, R67, R58. Billing and pharmacy have only two help topics |
| Sample | `stApps` | Only in the preview |

## Access

| What | Result | Needed |
|---|---|---|
| Words on the ground, light | 13.6 : 1. Small grey 6.7, amber 6.9, violet 7.6 | 4.5 |
| The same, dark | 12.9 : 1. Small grey 6.8, amber 9.3, violet 7.4 | 4.5 |
| White on the violet button, at its lightest corner | 5.1 light, 4.5 dark | 4.5 |
| Edge of a field | 3.5 light, 4.3 dark | 3 |
| Cards | Only a shadow, hardly any contrast. "Clear edges" under _Me_ draws a line, but nobody is told about it | A choice on the first day |
| Keys | 821 looked at, none below 48 x 48 pixels | 48 |
| Name for a screen reader | All 821 have one. The bar of the queue keeps saying "10 seen" after more people were seen | Count them |
| Letters at 150% and 200% | Everything can be reached. R71 | |
| Hindi | Fits everywhere. Reasons such as "Follow-up" and "Fever" stay English, and times change between "PM" and "pm". Nobody has checked the Hindi ([A11](AUDIT.md#all-apps)) | A reader |

The ratios are worked out from the colours in [`colors.dart`](app/packages/emd_ui/lib/src/tokens/colors.dart). The needed values are those of WCAG 2.1 AA, and 48 pixels is the rule of this project.

## The earlier points, looked at again

Text and reasons stay in [`AUDIT.md`](AUDIT.md#2-reception-app).

| Point | Still true? |
|---|---|
| R1 find a patient | The page is there. On a phone it is behind "More", not on top (R61) |
| R6 receipt | There. Lacks what makes it a receipt (R36) |
| R8 one open booking | Not after a new number (R52), and not within the queue (R22) |
| R9 admission | There. Step 2 forgets its answers (R49) |
| R10 money of a stay | There. The final bill is lost with a change of bed (R29) |
| R13 add a home visit | There. Cannot be given to somebody else afterwards (R57) |
| R14 gap in the register | Opens and closes, with the wrong address (R42) |
| R16 day end | Expenses and handover are there. New: R30, R31 |
| R17 computer | Bills are good now. Ten other pages are not (R70), still no keys (R73) |
| R2, R3, R4, R5, R7, R11, R12, R15 | Hold |
| A5 bell | There. An urgent one looks like the others (R19) |
| A6 sample people agree | No longer (R67) |
| A2, A7, A9 | Hold |
| A12 small grey lines | Holds |
| A10 screen reader in a browser, A11 Hindi | Still open, not tried here |

## For people to decide

- **Clinician ⚕:** what stops "Hand over" (R18, R24, R46), who hears "feels worse" and how fast (R19), which wards fit whom (R59).
- **Lawyer ⚖:** the register and supply to a ward (R41, R42), what the pharmacy's bill and a receipt must hold (R36, R39), cash above the limit (R38), what may come later at an admission (R49), whether a copy of the record needs a written yes (R65).
- **Aman:** whether a follow-up within 7 days is free in every clinic (R34), and what the desk may do without internet (R64).

Pregabalin stands rightly in the H1 list of the app: it was added in [May 2026](https://pib.gov.in/PressReleasePage.aspx?PRID=2263975).

## How this was checked

| Step | Result |
|---|---|
| A robot opened every screen of the four places, 390 wide, and pressed every button two levels deep | 98 openings, 46 screens, 1,879 presses, no crash |
| Walks with typing, as the person at work | More than 100. Marked _ran_ |
| Pictures: phone, small phone with letters at 200%, 150%, computer 1280 wide, dark, Hindi, first day, no internet, server down | Most screens of each place, not each one in each look |
| The code of every reception screen was read | Marked _code_ where nothing else was done |
| Rules on the web, 1 January 2027 | Linked where used. The list of H1 medicines is from a private site, not from the gazette |

**Not checked:** a real phone, a real printer, scanner or TV, a screen reader, the Hindi, real staff, a clinician, a lawyer.

**Pretend, and not counted as a fault:** sign-in, calls, printing, scanning, UPI and the server. All data is gone after a restart. They are listed in [`app/OPEN.md`](app/OPEN.md).
