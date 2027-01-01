# Audit of EMD Owner

_1 January 2027. Build 8, code state `cea67dd` ([PR #23](https://github.com/infroid/emd/pull/23)). Everybody in this text is made up. The audit itself changed nothing in the app. What was fixed afterwards stands under [What was done since](#what-was-done-since)._

**Who it is for:** the owner of a clinic, the owner of a hospital, head office of several branches. The hospital manager and the store keeper work in the same app. Five places of work, 59 screens.

## Short answer

- **Nothing crashes and no button is dead.** 2,275 presses on 59 screens, and the sign-in by hand.
- **It looks calm, and the first number is the right one.** "₹14,700 taken today" answers the owner's first question without a tap.
- **It is a good window, not yet a good steering wheel.** Looking works. The trouble starts when the owner decides something: a yes, a price, an order or a rule often ends in a friendly message and nothing behind it.
- **47 findings:** 16 stop the work or could harm somebody, 30 slow it down, 1 can wait. Of the 16 earlier points for the Owner, 7 hold and 9 hold in part ([below](#the-earlier-points-looked-at-again)).

**Fix these ten first.** They are in the order of harm, not of work.

| | What happens today | No. |
|---|---|---|
| 1 | The poster and the UPI address of Asha Clinic are those of **another clinic** | O17 |
| 2 | Duty offers two tired nurses for the ICU tonight as "Trained and rested" ⚕ ⚖ | O27 |
| 3 | A late autoclave can be switched on again, and is "ready" for a year after one typed word ⚕ | O26 |
| 4 | A double tap on "Allow" also answers the **next** request, which nobody has read | O21 |
| 5 | All patient files can be taken out without a passkey ⚖ | O22 |
| 6 | The log does not write down what the owner does ⚖ | O23 |
| 7 | Three of six kinds of yes change nothing | O20 |
| 8 | A price for next week is charged today | O18 |
| 9 | Store orders: the typed amount is ignored, and above ₹25,000 nobody is ever asked | O35, O36 |
| 10 | Nobody can start a hospital, add a ward or add a bed | O40 |

## What was done since

On the same day, after Aman's go-ahead: **the 16 points that stop the work are fixed**, each with a test that failed before. The tables below still tell what was found in build 8. The other 31 points are open, and O29 is fixed with the Nurse app.

| No. | Now |
|---|---|
| O17 | Each place has its own set-up. Poster, UPI address and fee of Asha Clinic are its own, and a page without a name cannot be printed |
| O18 | A price counts from its day, in every bill, token, bed and walk-in. The sheet shows both prices, and a later change can be called off |
| O20 | A yes does something for each kind: the stock is corrected, EMD can look for 30 minutes and the owner can end it, the desk sees that the copy may go out |
| O21 | After an answer the buttons rest for 0.9 seconds. There is no "Undo" yet |
| O22 | Taking out all data asks for the passkey, and stands in the log |
| O23 | What is decided, changed, stopped, invited or taken out writes its line in the same step, also for the owner |
| O24 | Nobody can remove or stop themselves |
| O25 | An invitation shows a code with a button to share it. The code opens the right job in the right place, once |
| O26 | A late machine stays out of use until a check with who, the result, the day and the certificate. Then it is ready from the day of the check. ⚕ |
| O27 | For a shift only people of the same ward with 11 hours of rest are offered, with their hours. Nobody free: the page says so. ⚕ ⚖ |
| O35 | What was typed is ordered |
| O36, O37 | Above ₹25,000 the orders wait, with a real request under "Yes or no" and on the manager's page. A yes sends them, a no puts the things back into the basket. The owner orders without asking |
| O40 | The door offers a clinic, a hospital or several branches. "Add a ward" gives a new ward its beds, or more beds to one that is there |
| O41 | A changed rule names who wants it. Somebody else says yes or no, the one who asked can take it back. The 41 bills are gone |
| O48 | The switch of the web page and the corrected word stay. Numbers say "This month", and a new clinic has none |

What still has to come from a server or from people is in [`app/OPEN.md`](app/OPEN.md).

## Where a decision gets lost

Red: it ends here, or it does something else than it says. Amber: it works, with a doubt or a detour.

```mermaid
flowchart LR
  subgraph Yes or no
    direction LR
    A[Request] --> B[Owner reads] --> C[Allow] --> D[It happens] --> E[In the log]
  end
  subgraph Store
    direction LR
    F[Low stock] --> G[Change amount] --> H[Above 25,000: ask] --> I[Yes] --> J[Order goes out] --> K[Goods in] --> L[Bill, pay]
  end
  subgraph Price
    direction LR
    M[New price] --> N[From a later day] --> O[Desk charges it]
  end
  subgraph Head office
    direction LR
    P[Change a rule] --> Q[Second yes] --> R[All branches]
  end
  subgraph Tonight
    direction LR
    S[ICU is one short] --> T[Who is rested?] --> U[On the list]
  end
  C:::bad
  D:::bad
  E:::bad
  G:::bad
  H:::bad
  I:::bad
  K:::slow
  L:::slow
  M:::slow
  N:::bad
  O:::bad
  Q:::bad
  R:::bad
  T:::bad
  classDef bad fill:#f7c9c9,stroke:#b22,color:#000
  classDef slow fill:#fbe6b8,stroke:#a70,color:#000
```

## From each side

The marks out of 5 are my own judgement, to show where to look first. They are not a measurement.

| Side | Mark | Why |
|---|---|---|
| First look | 4 | One big number, one material, one violet, own 3D pictures. Light and dark both hold |
| Look on a phone | 3 | Tidy, but many pages are the same white list. Charts are bare (O60). Some pictures say the wrong thing (O61) |
| Look on a computer | 4 | Tables and a side panel use the width |
| Ease of use | 3 | The daily jobs take one or two taps. The hospital's menu has 15 doors in no clear order (O56) |
| Numbers that agree | 2 | The bell, Today, the store, Duty and the branches each tell their own story (O44 to O49) |
| Logic after the first step | 1 | The weakest side. See the picture above |
| Buttons and links | 4 | None dead. Some numbers look like buttons and are not (O47), some notices lead to an empty page (O44) |
| Safety and privacy | 2 | O21 to O29 |
| Law ⚖ | 2 | Log, export, waste, rest between shifts, licences |
| Access | 4 | Contrast, keys and names are good. Large letters break big sums (O62) |
| Words | 4 | Short and plain. A few titles say nothing (O58) |
| First day | 2 | Clinic: good. Hospital and branches: nowhere to begin (O40) |

**How many taps, on a phone**

| Job | Taps | Could be |
|---|---|---|
| What came in today? | 0 | 0 |
| The month so far | 1 | 1 |
| Say yes to a refund | 2 | 2, with a moment to undo |
| Change a price | 4 and the sum | 4 |
| Who opened a record? | 3 | 3 |
| Free beds in the hospital | 0, it is on Today | 0 |
| Who is on duty tonight | 2 | 1: a line on Today when somebody is missing |

**Good, keep it**

- The day, the week and the month start with one large number.
- Every request shows who asks, what for and how much. "Decided" keeps the answer with its time.
- The owner of a hospital sees counts, and a patient's name only when a request is about that patient. EMD's own people need a yes to look.
- "Looked up 31 people, worth a look" opens, says why, and the sign-in can be stopped there.
- Prices are typed, and one list feeds desk, bills and web page.
- The week asks before somebody gets less than 11 hours of rest. Days off agree between Duty and Yes or no.
- Theatre refuses two operations in one room at the same time.
- Pages for "no internet" and "something went wrong" are clear, and lose nothing that was open.

## Findings

Levels as in [`AUDIT.md`](AUDIT.md#how-to-read-this): **Stops**, the job cannot be finished or somebody could be harmed. **Slows**, it works with a detour or costs trust. **Later**, nice to have. ⚕ a clinician decides, ⚖ a lawyer decides. The numbers go on from O16 there, so each number means one thing only.

**Seen by:** _ran_, done step by step in the app. _picture_, seen on the screen. _code_, read in the code and not tried.

### Money

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| O17 | **Stops** | Clinic: Poster, Fee and UPI | Asha Clinic is open, and the poster says **"Nair Family Clinic, Dr. Meera Nair, Reg. 00000"**. The UPI address is `nairclinic@example`. Printed like this, patients and money go to somebody else. It is a sample, but every clinic gets it: [`setup_controller.dart:142`](app/apps/provider/lib/features/setup/setup_controller.dart) | These pages read the clinic that is open. A test checks that one name is on all pages | ran |
| O18 | **Stops** | Prices | "From a later day" is kept, but the desk, bills, beds and walk-ins charge the **new price at once**. Only the price page looks at the day ([`prices.dart:63`](app/apps/provider/lib/shared/prices.dart)). The message says "for new bills", and the sheet says "Now ₹" with the future price | Every page asks for the price of a day. The sheet shows "₹500 now, ₹600 from 1 July" | code |
| O19 | Slows | Month | "Left over so far" forgets the share of visiting doctors. From 70% to 100%, it stays ₹68,400 | Take the shares off, or say "before the doctors' share" | ran |

### A yes, the log, and who may do what

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| O20 | **Stops** | Yes or no | "Allow" acts for a refund, a discount and a price. For a **stock correction, a copy of a record and EMD's look at a record nothing follows** ([`owner_asks.dart:216`](app/apps/provider/lib/shared/owner_asks.dart)). The stock stays wrong, the copy is never made | Each kind of request has an effect, or is not offered | code |
| O21 | **Stops** | Yes or no | After "Allow" the next request slides into the same place. **A double tap opened a record to EMD and paid back ₹500** | The button rests for a second. Then "Allowed, undo" for five seconds | ran |
| O22 | **Stops** ⚖ | Take all your data | "The files are being made" comes at once, **without a passkey**. [O2](AUDIT.md#4-hospital-owner-app) says it asks. An open phone is enough to take every patient file | Passkey first, and a line in the log | ran |
| O23 | **Stops** ⚖ | Who did what | The log is a fixed list. A new price, changed rights, somebody removed, a yes: **nothing of it appears**. The owner is the one person whom nobody can check | Every act of every job writes a line, also those of the owner | ran |
| O24 | **Stops** | People | The owner can press "Remove" and "Stop their sign-in" **on their own name**. "Signed out at once". Without a second owner nobody can undo it | Not for oneself. The last owner can only hand over to another one | ran |
| O25 | **Stops** | People, Invite | After "Send" there is **no code and no link**, only "Invited, not in yet". The app sends no SMS, so nobody can get in. A hospital's invite says "Join the clinic" | Show the code and a link to share | ran |

### Hospital: safety

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| O26 | **Stops** ⚕ | Machines | Autoclave 1 missed its pressure test by two days. It is out of use, but "Do not use" can be switched off without a question, and then it is in use with the late test. "The engineer was here" takes the word "ok", and the machine is **ready for 365 days** | A late safety check switches it off by itself. Back on only with a name, a date and the paper | ran |
| O27 | **Stops** ⚕ ⚖ | Duty | ICU is one short tonight. The page offers Rita Dsouza and Nikhil Jadhav as **"Trained and rested"**. Rita has 6 hours before and after, Nikhil none. The list is fixed ([`duty.dart:129`](app/apps/provider/lib/shared/duty.dart)), the week page would warn of both | One rule for rest on both pages. "6 hours of rest" beside the name | ran |
| O28 | Slows | Duty | It opens on "Night" at 1 PM and says "3 of 4 **here**" for a night that has not begun. Maternity has beds and no nurses | The shift of now. "3 of 4 planned". A line for each ward | ran, picture |
| O29 | Slows ⚕ | Theatre, as manager | At 1:05 PM an operation for **10:00 AM today** is saved without a word. The page reads world time, 5½ hours early ([`operation_sheet.dart:75`](app/apps/provider/lib/shared/operation_sheet.dart)). Also found in the [Nurse audit](https://github.com/infroid/emd/pull/28) | `minuteOfDay`, which the code already has | ran |
| O30 | Slows | Theatre | The bar has no hours on it. Each operation is drawn as 90 minutes, and "now" is always 1 PM | Hours below, the real length, the real now | picture, code |
| O31 | Slows | Hospital, Beds | A patient goes home, and the front page still says 79%, 9 free, 4 leaving. "Cleaning is on its way" takes the line away, while bed 312 stays 47 minutes late | One source for beds and front page | ran |
| O32 | Slows | Beds | The owner opens "A patient needs a bed" and can do nothing ([O8](AUDIT.md#4-hospital-owner-app)). On a phone the list of wards is missing, and the map of beds has no key to its colours | "Ask the manager", or no line at all. Wards as on a computer | ran, picture |
| O33 | Slows ⚖ | Licences | A spreadsheet instead of the paper is refused in small letters, and **"Save" works all the same**. A paper that was added cannot be opened later | Say "without a paper" before saving. Show the paper in the line | ran |
| O34 | Slows ⚖ | Waste | The slip is ticked without a picture, and any weight is taken. The rules ask for a daily register, bar codes, a [monthly record on the hospital's own website and a yearly report](https://ospcboard.odisha.gov.in/wp-content/uploads/2017/01/Duties-of-the-occupier.pdf) | A real picture, a question above a usual weight, the month as a file | ran |

### Store

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| O35 | **Stops** | To buy | 250 chosen, **270 "on the way"**. The typed amount is ignored (`items_controller.dart:87`, now [`store_items.dart`](app/apps/provider/lib/shared/store_items.dart)) | Order what was typed | ran |
| O36 | **Stops** | To buy | Above ₹25,000, "Ask the manager" says "The manager has the question". In truth **everything is "on the way" at once**, there is no order, and nobody has a question. The owner has to ask the manager too | A waiting order, a request under Yes or no. The owner orders directly | ran |
| O37 | **Stops** | Orders, Beds | Order 1190 "Waits for the manager", and no page has a yes for it. "Order of ₹56,900" can be allowed in Beds, and then nothing changes in Store, Orders or Decided | All orders that wait are under Yes or no | ran |
| O38 | Slows | Orders, Goods in | 9,999 of 400 pieces come in without a question. An order with a wrong bill stays "Here" for good after "the rest will be paid" | "More than ordered?" and a way to "To pay" | ran |
| O39 | Slows | Ward requests | "Send it" stays grey until every line is ticked. What is not in stock blocks the rest | "Not here" for a line, and send the others | ran |

### Starting, and several branches

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| O40 | **Stops** | First day | The door offers only "Start a new clinic". An empty hospital says "No wards yet", head office "No branches yet", both without a button. **No page in the app adds a ward or a bed** | Clinic, hospital or branches at the door. "Add a ward" with its beds | ran, code |
| O41 | **Stops** | Rules | A changed rule "waits for a second yes". **No page can give it.** The bell says "2 things need your yes" and opens Rules, where nothing waits. "Would have touched 41 bills" stands on every rule | The request goes to a second person by name. Count the bills, or leave it out | ran |
| O42 | Slows | Branches | A new branch is neither on the board nor in Rules. Pune took ₹6,08,760 yesterday here, and ₹87,000 in its own app. "164 people" there, 13 in People, 74 to pay for in the plan | One source, and a test that compares | ran, picture |
| O43 | Slows | Head office | No people, no decisions, no log and no plan. The board is half empty. The name and address of a clinic cannot be changed after the set-up, because nothing leads to that page | The same five jobs as the owner, for all branches. A line "Name and address" | ran |

### Numbers and pages that agree

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| O44 | Slows | Bell | "**3** things need your yes" beside "**5** things need you", and it stays after all five are answered. "Oxygen is running low" opens a store without oxygen. "Reshma Pawar cannot come tomorrow" is not in Duty ([A5](AUDIT.md#all-apps) holds only in part) | Notices come from the same lists, and go when done | ran |
| O45 | Slows | Hospital, Today and log | A hospital of 80 beds has the 22 seen, 8 waiting, 1 missed of the clinic. Its log shows the clinic's tokens and a doctor who is not in its staff | Numbers and people of the hospital | ran |
| O46 | Slows | Today, Month | Half a day stands beside full days. "₹5,23,600 less than a week ago" comes from one payment of an insurer. Two such payments press the month chart flat. A screen reader hears "the last 7 days" for the chart of a month | Compare until the same hour. Insurers apart from the desk | picture, code |
| O47 | Slows | Today | Seen, waiting, missed, "Claims not paid yet ₹8,17,000" and the departments look like the numbers that open, and do nothing ([O1](AUDIT.md#4-hospital-owner-app) says they open) | Each opens its list, or looks different | ran |
| O48 | **Stops** | Web page | "Live" off and "Fix it" are **forgotten when the page is left**: [`ow_site_screen.dart:21`](app/apps/provider/lib/features/owner/ow_site_screen.dart). The owner believes the web page is down. 412, 96 and 61 are fixed, even for a clinic that opened today | Keep the switch. Real numbers with "this month", or none | ran |
| O49 | Slows | People, Help, log | Everybody has the phone number +91 90000 04410. Sana works 9 to 5 and is here "until 8 PM". Registration says "Signing is locked", People says "may sign" ⚖. Help says "Open Staff, then Invite": the page is "People", the button "Invite someone" | One list of sample people, and help that uses the words of the buttons | ran |

### Ease of use

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| O50 | Slows | Web, after a reload | The page forgets where somebody works: People of the **hospital** came back as People of the **clinic**. The address stays `#/owner` while Beds is open. The forgotten place is known in [`OPEN.md`](app/OPEN.md), the mix-up is new | Remember the place. An address for each page | ran |
| O51 | Slows | Rights | Rights that were changed are lost with Back, without a question. A new job for somebody counts at the first press. The hospital's page lists the jobs of a clinic: no ward nurse, lab, store or manager | "Save or leave?" and one question before a job changes. The jobs of the place | ran |
| O52 | Slows | Add an expense | "Save" stays grey and does not say why. Two fields have the same name, "For what" | The missing field says it. "Kind" and "Note" | ran |
| O53 | Slows | Prices | ₹0 is saved as a price without a question | "Free from today?", and the same for a sum ten times as high | ran |
| O54 | Slows | First day | With one person, the plan says "3 doctors, ₹5,397". Month shows an empty white stripe. Prices shows the same picture twice | The true count. Hide what is empty | picture |
| O55 | Slows | Who did what, Prices | The log has 30 equal rows, 212 words and 2.4 screens. Prices is 2.2 screens. Today in the hospital is 1.6 screens | Group the log by day, the odd ones first. Prices by kind, closed | picture |
| O56 | Slows | Hospital | 15 doors: ten round pictures and five lines. Store is above, Orders and Ward requests are below. "Rights" stands alone in the last row. In the clinic, People is in the menu and in the bar | Four groups: Patients, People, Store, Papers. Most used first | picture |
| O57 | Slows | Yes or no | No request says since when it waits. EMD's own wish fills half of the page, and the money is a small line below it. [MocDoc](https://apps.apple.com/in/app/mocdoc/id1071228117) has an approval flow too, so this page has to be better | "5 wait, ₹500" on top, each with its age. Money and patients before EMD | picture |
| O58 | Slows | Titles | "One of the staff", "Branch" and "Item" stand where the name should be, and the name comes below. "-2 days" means two days late, "0 days" means today | The name as the title. "2 days late", "today" | picture |

### Look

| No. | Level | Where | What happens | Better | Seen by |
|---|---|---|---|---|---|
| O59 | Slows | Whole app | After the first page most pages are a title, a picture and a white list. In the clinic, Today is 1.4 screens long and much of it is the space between the cards | See "What would make it impressive" | picture |
| O60 | Slows | Charts | Seven bars without a day, a value or a mark for today. They cannot be pressed. "This week" is the last seven days | M T W T F S S, today in full violet, press a bar for its sum | picture |
| O61 | Slows ⚕ | Pictures | A **thermometer** for the autoclave, a **nebuliser mask** for the suction pump, a **car** on a driving licence for hospital licences, a **QR scan** for the ultrasound room, a **gift with a heart** for the store, a family for staff pay, a flag for fire safety | New pictures for these seven. They are this project's own trade | picture |
| O62 | Slows | Letters at 200%, 390 wide | Big sums break inside the number: "₹69,95" and "0". "Who did what" runs 16 pixels out of the page. The words in the bar do not grow | A sum shrinks, it never breaks. Two rows for the filters | ran |
| O63 | Later | Colours | Red bars stand beside amber numbers in the store. One violet does every job, so what needs the owner does not stand out from what is only pretty | Amber and red only for what needs somebody, and the same everywhere | picture |

## What would make it impressive

The material is good enough. The app lacks _life_, and one picture on each first page that only an owner would want. In this order:

1. **Today is a ring.** What came in against a usual day, filling as the day goes on. Under it the week with its days, and a bar opens when pressed.
2. **Yes or no is a stack of cards.** One card, one decision, a swipe or a button, then "Allowed, undo". The stack gets smaller, and an empty stack feels good.
3. **The hospital is a house.** Floors with their beds filled, one glance for 80 beds, a red dot where somebody waits. It replaces ten round pictures as the way in.
4. **Tonight is one line.** "ICU is one short" with the faces of who could come, and their hours of rest as a bar.
5. **Head office sees its branches beside each other.** Three rings, same scale, the weak one on top. Now half of that page is empty.
6. **The month is a river.** What came in on the left, where it went on the right, what is left at the end.

Each of these replaces something that is there, so no page gets fuller. Movement stays off for people who have switched it off.

## Each screen

"Good" means that nothing was found beside the general points (O50, O59, O62).

| Place | Screens | Result |
|---|---|---|
| Door | `stSignIn` | O40 |
| | `stInvite` | O25 |
| | `stWhich`, `stPin`, `stMe`, `stOwn`, `stNoticesSet` | Good |
| | `stHelp`, `stNotices` | O49, O44 |
| Owner | `owDay` | O44, O45, O46, O47, O59, O60 |
| | `owTaken`, `owDue` | O46, O62 |
| | `owMonth` | O19, O46, O52, O54, O60 |
| | `owApprove`, `owDecided` | O20, O21, O57. The list of what was decided is good |
| | `owStaff`, `owPerson`, `owRole` | O24, O25, O49, O51, O58 |
| | `owClinic` | O56 |
| | `owHouse` | O31, O56 |
| | `owPrices` | O18, O53, O54, O55 |
| | `owSite` | O48 |
| | `owLog` | O23, O45, O55, O62 |
| | `owPlan`, `owPay`, `owExport` | O22, O54. Pay is clear |
| Set-up | `suFee`, `suPoster` | O17 |
| | `suClinic`, `suYou`, `suHelper` | O17, O43: no way to them after the first day |
| | `suCheck` | O49 |
| | `suHours`, `suImport`, `suPatient` | Good |
| Hospital | `mgHome`, `mgBeds` | O31, O32, O37 |
| | `mgDuty`, `mgWeek` | O27, O28. The week is good |
| | `mgTheatre` | O29, O30, O61 |
| | `mgMachines` | O26, O58, O61 |
| | `mgLicences`, `mgWaste` | O33, O34, O61 |
| | `mgQuality` | Good |
| | `mgLeaving` | O31. Only the manager has it |
| | `stWeek`, `stWrong` | Good |
| Store | `skStock`, `skItem`, `skBuy` | O35, O36, O58, O63 |
| | `skOrders`, `skOrder`, `skReceive` | O37, O38 |
| | `skAsks` | O39 |
| Head office | `chBoard`, `chBranch` | O42, O43, O58 |
| | `chRules` | O41 |
| | `chNew`, `chMove`, `chItems` | O42. Moving a patient and joining double items are good |
| Sample | `stApps` | Only in the preview |

## Access

| What | Result | Needed |
|---|---|---|
| Words on their ground, light and dark | 5.7 : 1 and more | 4.5 |
| Faint grey for arrows and switched-off keys | 3.2 to 3.5 : 1 | 3 |
| Cards | Only a shadow, hardly any contrast. "Clear edges" under _Me_ draws a line, but nobody is told about it | A choice on the first day |
| Keys | None below 48 x 48 pixels | 48 |
| Name for a screen reader | Every key has one. The chart of the month has the wrong words (O46) | All |
| Keyboard in a browser | Tab, Enter, Escape and a clear ring. Back works | All |
| Letters at 200% | Everything can be reached. O62 | |
| Hindi | Fits everywhere. The texts of requests and the names of wards stay English. Nobody has checked the Hindi ([A11](AUDIT.md#all-apps)) | A reader |

The ratios are worked out from the colours in [`colors.dart`](app/packages/emd_ui/lib/src/tokens/colors.dart). The needed values are those of WCAG 2.1 AA, and 48 pixels is the rule of this project.

## The earlier points, looked at again

Text and reasons stay in [`AUDIT.md`](AUDIT.md#4-hospital-owner-app).

| Point | Still true? |
|---|---|
| O1 what is behind a number | Taken, due and the month open. Seen, waiting, missed do not (O47) |
| O2 pay and export | Both are there. The export asks for no passkey (O22) |
| O3 month | There. The doctors' share is not taken off (O19) |
| O4 prices | Typed, added, taken off. A later day is not kept to (O18) |
| O7 the hospital's day | Money and departments are right. Visits and log are the clinic's (O45) |
| O8 beds | All 80 are there. The owner still can do nothing with a request (O32), and the front page does not follow (O31) |
| O10 duty | The week asks about rest. "Who can come tonight" does not (O27) |
| O13 store | Batch and end date are asked at the door. The order before it is broken (O35, O36, O37) |
| O15 branches | Money and beds are there. A new branch gets lost (O42), a rule has no second yes (O41) |
| O5, O6, O9, O11, O12, O14, O16 | Hold. O9 for the manager, with a new fault (O29). O16 in the set-up, not in the settings afterwards (O17) |
| A5 bell | There, not in step with the lists (O44) |
| A6 sample people and sums agree | No longer across places (O42, O45, O49) |
| A12 small grey lines | Holds |
| A10 screen reader, A11 Hindi | Still open, not tried here |

## For people to decide

- **Clinician ⚕:** what may put a late autoclave back into use, and for how long (O26). Who counts as rested and trained for the ICU (O27).
- **Lawyer ⚖:** what the log has to hold and for how long (O23), what a full export needs (O22), rest between shifts (O27), the waste register (O34), and the rate card: prices on show in the local language and in English are asked for [where the central rules of 2012 apply](https://medicaldialogues.in/amp/news/health/hospital-diagnostics/mandatory-display-of-charges-by-private-hospitals-under-clinical-establishments-act-mos-health-160239).
- **Aman:** whether an owner decides alone or large sums need a second person (O21, O36), and whether hospitals and branches are set up by themselves or by EMD's people (O40). Until somebody decides, one yes is enough and a hospital can start by itself.

## How this was checked

| Step | Result |
|---|---|
| A robot opened every screen of the five places, 390 wide, and pressed every button two levels deep | 124 openings, 59 screens, 2,275 presses, no crash |
| Walks with typing, as the person at work | About 65. Marked _ran_ |
| The same 124 openings in dark, Hindi, 1280 wide, empty, failing and offline | No crash |
| The same with letters at 200% | One page runs over (O62) |
| The real web build in a browser | Starts in under 6 seconds, no error. Keyboard, Back, reload, unknown address |
| The project's own tests for these parts | 655 passed, none failed |
| The code behind each finding | Marked _code_ where nothing else was done |

**Not checked:** a real phone, a screen reader, the Hindi, real owners, a clinician, a lawyer, and the project's whole test suite.

**Pretend, and not counted as a fault:** sign-in, calls, printing, files, payments and the server. All data is gone after a restart. They are listed in [`app/OPEN.md`](app/OPEN.md).
