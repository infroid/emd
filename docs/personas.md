# Who uses EMD, and which app each one gets

_29 Dec 2026. Extends the people of the PRD (section 2) and the 14 roles of the core plan. What a role may see is fixed there, this page says which app it gets._

**Rule:** five apps, one look. A person installs one of them, picks where they work, and sees only what belongs there.

| | App | For whom | Where do you work? | Other jobs in it |
|---|---|---|---|---|
| 1 | **EMD Owner** | Who owns or runs the place | Clinic · Hospital · Several branches | Hospital manager · Store |
| 2 | **EMD Reception** | Who receives people | Clinic · Hospital | Billing · Pharmacy |
| 3 | **EMD Doctor** | Doctors | My own practice · Small clinic · Hospital · At home | Lab reports · Scans |
| 4 | **EMD Nurse** | Nurses | On my own · Small clinic · Hospital · Home-care team | Lab |
| 5 | **EaseMyDisease** | Patients and families | | |

## What each place shows

| App | Place | Bottom bar | Also there |
|---|---|---|---|
| Owner | Clinic | Today, Yes or no, People, Clinic | Prices, rights, web page, log, plan |
| | Hospital | Today, Yes or no, **Hospital**, People | Beds, theatre, duty and its week, machines, store, waste, quality, licences. Counts, never the name of a patient |
| | Several branches | Branches, Rules, Items | New branch, moving stock |
| Reception | Clinic | Queue, Bookings, Calls, Day end | Walk-in, tokens, fee, home visits, waiting-room screen |
| | Hospital | Queue, Stays, Bills, **More** | Bookings, calls, admission, home visits, claims, day end |
| Doctor | My own practice | Today, Patients, Follow-ups, Clinic | Consult, prescription, own fees and web page |
| | Small clinic | Today, Patients, Follow-ups | The same without fees and settings |
| | Hospital | Today, Round, Patients, Follow-ups | Ward stay, chart, what comes next, discharge, own operations |
| | At home | **Visits, Requests**, Patients, Follow-ups | Way there, area and hours, consult, earned, "Not safe" |
| Nurse | On my own | **Visits, Requests, Patients, Earned** | Area and hours, vitals, items used, "Not safe" |
| | Small clinic | Queue, Supplies | Vitals, very high BP, jobs such as a dressing, items used |
| | Hospital | Ward, Medicines, Theatre, Handover | Beds, first check, chart, vitals, supplies |
| | Home-care team | **Visits**, Supplies | Vitals, items used, "Not safe" |

Every staff app also has notices, an urgent call, own details and help. Whoever works in shifts has *My week* and *Something went wrong*. What each page is for: [`AUDIT.md`](../AUDIT.md).

*Me* is the last place in every app. Bold: new on 29 Dec 2026, the rest are the screens that were there, put together again.

## Where each job went

| Job that had its own app | Now |
|---|---|
| Hospital manager, store | Owner, under *Other jobs*. The owner of a hospital also opens these pages from *Hospital* |
| Head office of a chain | Owner, *Several branches* |
| Billing, pharmacy | Reception, under *Other jobs*. A hospital reception also has stays, bills and claims |
| Pathologist, scan room | Doctor, under *Other jobs* |
| Lab technician | Nurse, under *Other jobs* |
| Waiting-room screen | A page that the reception opens on the TV |

**Left out of the five:** the console of EMD's own people, and the web pages for patients without the app. Both stay on the web.

**Not an app:** cleaners and porters scan a bed code on a ward phone, an outside engineer or partner lab gets a link to one job, a visiting surgeon is a Doctor with an end date.

## How it is built

- **One Flutter codebase.** `app/apps/patient` makes the patient app, `app/apps/provider` makes the other four: `dart run tool/apps.dart web`. Each has its own name, icon and place on the phone.
- **Who is in which app:** `lib/shared/staff_app.dart`. **Which screens a place holds:** `lib/app/roles.dart`. A screen that is not listed cannot be opened, whatever address is typed.
- **Trade-off:** five apps in a store mean five reviews for each release. In return a nurse sees no word about bills, and an icon says whose app it is. A solo doctor still needs only one: the owner's pages are under *Clinic*.

```mermaid
flowchart LR
  S[Sign in] --> Q[Where do<br/>you work?] --> A[That place opens]
  A --> M[Me] -- another place --> Q
  D[Computer at the<br/>reception] --> PIN[4-digit PIN<br/>per person] --> A
```

## A visit at home

```mermaid
flowchart LR
  R[Reception<br/>hands it out] --> V
  Q[Request, no name<br/>and no address] -- yes --> V[Visit]
  V --> W[On my way] --> H[I am here] --> T[To do: vitals,<br/>dressing, injection]
  T -- no doctor's order --> X[Stays shut,<br/>call the doctor]
  T -- off range --> C[Call the doctor<br/>before leaving]
  T -- all done or a reason --> F[Finish, fee]
```

- The patient sees the step and the time, never where the nurse is on a map.
- "Not safe" calls 112 or tells the team, without a question first.
- What a clinician and a lawyer have to confirm: [`app/OPEN.md`](../app/OPEN.md).

## Who needs what, by size

T1 solo clinic · T2 multi-doctor clinic or small hospital · T3 multi-specialty hospital · T4 chain. **Bold** device: designed for it first, the other one works too.

| Person | App | Device | T1 | T2 | T3 | T4 | Replaces |
|---|---|---|:-:|:-:|:-:|:-:|---|
| Patient, caregiver | EaseMyDisease | **Phone** | ● | ● | ● | ● | Paper files, reminder apps |
| Doctor | Doctor | **Phone, laptop** | ● | ● | ● | ● | Prescription pad |
| Doctor or nurse who goes to homes | Doctor, Nurse | **Phone** | ● | ● | ● | ● | Phone calls, a notebook |
| Front desk, helper | Reception | Phone (T1), **computer** | ● | ● | ● | ● | Register, tokens, booking calls |
| Owner | Owner | **Phone**, laptop | ● | ● | ● | ● | Evening phone call, bill book |
| Waiting room | Reception, on a TV | **TV** | | ● | ● | ● | Shouting names |
| Nurse | Nurse | **Phone, tablet** | | ● | ● | ● | Ward registers, whiteboard |
| Lab technician | Nurse, other jobs | **Computer**, phone for rounds | | ◐ | ● | ● | Slips, registers |
| Pathologist, radiologist | Doctor, other jobs | **Laptop** | | | ● | ● | Signature stamp |
| Pharmacist | Reception, other jobs | **Computer**, phone at the shelf | | ● | ● | ● | Stock and H1 books |
| Billing clerk | Reception, other jobs | **Computer** | | ● | ● | ● | Bill book, claim folders |
| Store keeper | Owner, other jobs | **Computer**, phone at the shelf | | | ● | ● | Store register, Excel |
| Hospital manager | Owner, other jobs | **Computer**, tablet | | ◐ | ● | ● | Whiteboard, duty chart |
| Chain head office | Owner, several branches | **Computer** | | | | ● | Monthly Excel |

● yes · ◐ part of it: T2 sends tests to an outside lab, and a small hospital has one board of beds.

## One person, several seats

| Who | What happens |
|---|---|
| Solo doctor | One app, Doctor. The owner's pages are under *Clinic*, walk-in and fee in the queue |
| Doctor or nurse in two places | Picks the place, the records of two places never mix |
| Shared computer at the reception | PIN per person. A PIN can never sign a prescription |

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

Same order as the phases of the PRD: **Phase 1** Doctor, Front desk, Owner, console · **Phase 2** Pharmacy, Billing, waiting-room screen, clinic nurse · **Phase 3** Nurse in a hospital, Lab, Store, Hospital, claims, visits at home · **Phase 4** Head office. All are designed now, so nothing in Phase 1 has to be redone. Only Phase 1 should be sold.
