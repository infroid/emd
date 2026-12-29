# Doctor interview guide

**Goal:** test six guesses in the plan with solo-clinic doctors before any code is written. Learn, do not sell.

- **Who:** 8 doctors. 6 run a solo clinic (1 doctor, 0 to 2 helpers) in general medicine, family medicine, diabetes or BP. 2 run a clinic with 2 to 5 doctors, only to compare.
- **Mix:** at least 2 on paper, at least 2 paying for software, at least 2 outside the metros, at most 3 people you already know. Friends are kind, and kind answers mislead.
- **How:** 30 minutes, in person or on a call. Notes on paper, no recording.
- **After each one:** fill a column in [answer-sheet.xlsx](answer-sheet.xlsx) the same day. Its Result tab counts the answers.
- **Invites:** [invite.md](invite.md)
- **Trying the app:** 3 of the 8 doctors try it right after the talk, never before: [app-test.md](app-test.md)

Numbers marked 🟡 are assumed.

## Four rules

1. Ask what happened last week or last month, not what they would do.
2. Do not describe the product before question 9.
3. After you say the price, stay silent until the doctor speaks.
4. No patient details. If the doctor names a patient or shows a record, stop them politely and write nothing.

## Open with this (1 min)

> Thank you for your time. I am planning software for small clinics, and I want to learn how your clinic works before building it. This is not a sales call. Please do not share any patient's name or details. I will take notes under a code, not your name, use them only to decide what to build, and delete them within 6 months. You can ask me to delete them sooner. Is that all right?

Go ahead only on a yes. The 6 months is a promise you make 🟡, so change it here if you want another period.

## Questions (29 min)

Short on time? Ask only the ones marked ★ (16 min).

| # | Ask | Listen for | Min |
|---|---|---|---|
| 1 | Please walk me through yesterday at the clinic, from opening to closing. | Patients a day, helpers, how prescriptions are written, device on the desk | 3 |
| 2 ★ | What do you use today for appointments, prescriptions, records and payments? | Names of tools, what they pay, what they stopped using and why | 3 |
| 3 | What was the last tool or service you paid for in the clinic? How did you decide? | Bought in the last 2 years or not, who else had a say | 2 |
| 4 ★ | What do you do today when a patient does not come back? | A real example from last month, how they found out, who calls, whether a tool does it | 5 |
| 5 | About how many patients who were due back last month did not come? What do you charge for a return visit? | Where the number comes from, free return visits and for how many days | 2 |
| 6 | How do patients reach you between visits? | WhatsApp or calls, own number or the clinic's, who replies, what gets sent | 3 |
| 7 | Which languages can your patients read on their phone? | Hindi, English, Hindi in English letters, voice notes, any other language | 2 |
| 8 ★ | Read out the four jobs below. If a tool did only one of these well, which one? Which one matters least? | The first pick, before any explaining | 2 |
| 9 ★ | Read out the idea below. What would worry you about this? Then: could your helper show a QR code to each patient? Do most of your patients own a smartphone? | Time to read replies, a missed urgent reply, who is responsible, who reads first. A clear yes or no to both QR questions | 3 |
| 10 ★ | What would you expect this to cost a month? Then say our price, below. | Their number first, then the reaction, then the price that is an easy yes | 3 |
| 11 | Two small requests, below. | A real yes with a start date, or a polite maybe | 1 |

**Four jobs (question 8).** Start from a different letter each time.

- **A.** Write prescriptions faster
- **B.** Know which patients were due back and did not come
- **C.** Know which patients are not getting better between visits
- **D.** Handle bookings and payments

**The idea (question 9).** Read it as it is, then stop.

> A few days after a visit, the clinic asks the patient how they are. A patient with our app gets a notice there. A patient without it scans a QR code at your desk, which opens a web page and puts the check-in and the next visit in the phone's calendar. If a patient has neither, your helper calls. Software sorts the replies so that worrying ones reach you first. You decide what to do. Patients who are due back get a reminder in the app, or a call from your helper.

**The price (question 10).** Write down their number first.

> The price we are considering is ₹2,499 a month for one doctor. With GST it is ₹2,949.

If the answer is no: *"At what monthly price, everything included, would it be an easy yes?"*

**The requests (question 11).**

1. *"For one week, could your helper count two numbers each day: patients due back, and patients who came? Only counts, no names."* A doctor who agrees to this small effort means it more than one who says "nice idea".
2. *"May I contact you again? And who else should I speak to?"*

## What each answer decides

Set before the first interview, so the answers cannot bend the rule. A guess **stays** if at least 60% of solo doctors support it, and is **rethought** if at least 50% go against it 🟡. Nothing is decided before 5 solo doctors.

| Guess in the plan | Supported when the doctor | If it fails |
|---|---|---|
| Solo clinic is the first customer | decides alone and has paid for a clinic tool or service in the last 2 years | Interview five clinics with 2 to 5 doctors before building |
| Follow-up is the job to sell first | already does something about missing patients and picks B or C | Lead with the job picked most, keep follow-up as a feature |
| ₹2,499 a month works | says yes at ₹2,949 with GST and agrees to the one-week count | Test a lower base price, for example ₹1,499, with speech at cost ([prices to test](../plan/index.html#pricing)) |
| Nobody else does this follow-up well | has no tool, or one that does not chase patients | See a demo of the tool they named, then narrow the idea |
| Patients scan a QR code and answer in the app or on a web page | says the helper can show the code to each patient, and most patients own a smartphone | Lean on the call list for the helper, and ask the owner about WhatsApp again |
| Hindi and English are enough to start | says most patients can read one of them | Add the language named most |

**Two traps in the plan to watch**

- **Free return visits.** The plan says 8 extra visits a month at ₹400 pay for the product. If return visits are free, that sum fails. Question 5 checks it.
- **Lowest workable price.** Running cost is about ₹816 a doctor a month 🟡, plus hosting of ₹12,150 a month shared by all paying doctors. With 25 doctors that is ₹1,302 each. A 30% margin then needs about ₹1,860 a month before GST (1,302 ÷ 0.7), or ₹2,195 with GST. If easy-yes prices sit below that, cut cost or change the offer. Do not just lower the price.

**What this cannot prove.** Eight talks can show a guess is wrong. They cannot prove a price is right. Only paying doctors can.

## Keep it clean

- **Consent and purpose:** the opening lines. **Access:** only you. **Retention:** 6 months 🟡.
- Names and phone numbers stay in your phone. The sheet uses codes D1 to D10.
- The filled sheet stays in your private drive. This repo is public, so never commit it.
- No money or gifts. They bend the answers. Offer a one-page summary of what all the clinics said, without names.
- Do not share the landing page yet. Its claims are still under review.
- If a doctor asks for medical or legal advice, say that you cannot give it.

## Where the facts come from

Plan as of 25 December 2026: [first-slice PRD](https://github.com/infroid/emd/blob/d03b0ee16bcc66c88b006cd6336448fbd1dc5cf0/docs/prd/first-slice-solo-clinic.md) (assumptions in section 2, costs in section 13), [decisions](https://github.com/infroid/emd/blob/d03b0ee16bcc66c88b006cd6336448fbd1dc5cf0/docs/decisions.md) 3, 5 and 12, and [sources](https://github.com/infroid/emd/blob/d03b0ee16bcc66c88b006cd6336448fbd1dc5cf0/docs/plan/sources.html). If a doctor asks what others charge: Practo Ray ₹999 to ₹1,499 a month on yearly plans, Eka Care ₹16,999 a year plus GST, the government's eSushrut@Clinic an estimated ₹299 to ₹499 a month.
