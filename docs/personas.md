# Who uses EMD, and which app each one gets

_28 Dec 2026. Extends the people of the PRD (section 2) and the 14 roles of the core plan. What a role may see is fixed there, this page says which app it gets._

**Rule:** one person at work sees one app, made for one job. It holds only the screens of that job, so a front desk app cannot open a prescription: the screen is not in it.

## How it is built

- **One Flutter codebase**, two store apps: *EaseMyDisease* for patients, *EMD Clinic* for staff.
- **Each staff role is an app of its own inside it:** own name, first screen, menu and web address (`/desk`, `/ward`, `/lab` and so on). Sign-in decides which one opens. The list is `app/apps/provider/lib/app/roles.dart`.
- **One role can be built alone** with `--dart-define=EMD_ROLE=nurse`, if a hospital wants only that on its phones.
- **Trade-off:** ten separate store apps would mean ten reviews and ten updates, and a solo doctor would install three. Splitting one off later needs no rewrite.

```mermaid
flowchart LR
  S[Sign in] --> Q{How many<br/>seats?}
  Q -- one --> A[That app opens]
  Q -- more --> P[Pick where<br/>you work today] --> A
  A --> M[Me: switch app,<br/>lock, language]
  M --> P
  D[Shared desk<br/>computer] --> PIN[4-digit PIN<br/>per person] --> A
```

## The apps

T1 solo clinic · T2 multi-doctor clinic or small hospital · T3 multi-specialty hospital · T4 chain. **Bold** device: designed for it first, the other one works too.

| Person | App | Device | T1 | T2 | T3 | T4 | Holds | Replaces |
|---|---|---|:-:|:-:|:-:|:-:|---|---|
| Patient, caregiver | EaseMyDisease | **Phone** | ● | ● | ● | ● | Tracking, records, visits, SOS | Paper files, reminder apps |
| Patient without the app | Clinic web pages | **Phone** | ● | ● | ● | ● | Book, visit, check-in, sharing | Phone calls |
| Doctor | Doctor | **Phone, laptop** | ● | ● | ● | ● | Queue, consult, sign, follow-ups, patients, reports, ward round | Prescription pad |
| Front desk, helper | Front desk | Phone (T1), **computer** | ● | ● | ● | ● | Queue, walk-in, booking, fee, call list, admission, day end | Register, tokens, booking calls |
| Owner | Owner | **Phone**, laptop | ● | ● | ● | ● | The day in numbers, yes or no, staff, prices, web page, log, plan | Evening phone call, bill book |
| Waiting room | Waiting-room screen | **TV** | | ● | ● | ● | Token numbers only | Shouting names |
| Nurse | Nurse | **Phone, tablet** | | ● | ● | ● | Beds, vitals, medicine round, tasks, theatre stops, handover | Ward registers, whiteboard |
| Lab technician | Lab | **Computer**, phone for rounds | | ◐ | ● | ● | Samples, results, two checks, machines, collection round, scan room | Slips, registers |
| Pathologist, radiologist | Lab, with the signing screens | **Laptop** | | | ● | ● | Second check, scan report | Signature stamp |
| Pharmacist | Pharmacy | **Computer**, phone at the shelf | | ● | ● | ● | Counter, hand-over, refills, stock, H1 register, ward trays | Stock and H1 books |
| Billing clerk | Billing | **Computer** | | ● | ● | ● | Cashier, dues, day close, stays, claims | Bill book, claim folders |
| Store keeper | Store | **Computer**, phone at the shelf | | | ● | ● | Stock, orders, goods in, ward requests | Store register, Excel |
| Branch or hospital manager | Hospital | **Computer**, tablet | | ◐ | ● | ● | Beds, leaving today, theatre, people, machines, waste | Whiteboard, duty chart |
| Chain head office | Head office | **Computer** | | | | ● | Branches, rules, new branch, one item list | Monthly Excel |
| EMD support | EMD console | **Computer** | | | | | Doctor checks, clinics, tickets, one-record access | not for sale |

● yes · ◐ part of it: T2 sends tests to an outside lab, and a small hospital has one board of beds.

**Not an app:** cleaners and porters scan a bed code on a ward phone, an outside engineer or partner lab gets a link to one job, a visiting surgeon is a Doctor with an end date.

## One person, several seats

| Who | Seats | What happens |
|---|---|---|
| Solo doctor | Doctor and Owner | One app, Doctor. The owner's screens sit under *Clinic*, so nobody switches between patients |
| Solo doctor without a helper | also Front desk | Walk-in and fee are in the doctor's queue |
| Doctor in two places | Doctor at A, Doctor at B | Picks the place, never mixes patients |
| Shared desk computer | Many people, one screen | PIN per person. A PIN can never sign a prescription |

## What crosses from app to app

```mermaid
flowchart LR
  P[Patient app<br/>or web page] -- books, pays --> F[Front desk]
  F -- arrived --> D[Doctor]
  D -- signed medicines --> PH[Pharmacy]
  D -- tests --> L[Lab]
  D -- admit --> H[Hospital, Nurse]
  L -- report, after two checks --> D
  H -- requests --> PH & ST[Store]
  PH & L & H -- lines --> B[Billing]
  D -- prescription, day 3 question --> P
  B -- receipt --> P
  B & H & F -- counts, no names --> O[Owner, Head office]
```

## Order of building

Same order as the phases of the PRD: **Phase 1** Doctor, Front desk, Owner, console · **Phase 2** Pharmacy, Billing, waiting-room screen, clinic nurse · **Phase 3** Nurse, Lab, Store, Hospital, claims · **Phase 4** Head office. All are designed now, so nothing in Phase 1 has to be redone. Only Phase 1 should be sold.
