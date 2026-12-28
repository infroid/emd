# Features: kept, put back, moved, left out

The calm screens in this folder were compared with the earlier app and the earlier landing page, screen by screen,
in the running apps. The earlier apps are deleted. Git still has them: `mockup/vnext` and `mockup/project` in commit
`d03b0ee` (pull request 2). Use this list to check any new screen: it is
done when it still does everything named here. How it should look is in [`DESIGN.md`](DESIGN.md).

- **844** features were already there. They are listed by screen at the end.
- **41** had been lost or weakened. They are back.
- The rest moved one tap deeper, or were left out on purpose. Both are listed here.

## Put back

**Four that matter for safety, or for a whole task**

- The glucose target says "fasting" and the heart rate range says "at rest".
- A paper prescription can be saved, and is kept in Medicines, Past, Papers.
- A doctor is found by an everyday word: heart, sugar, BP, asthma, knee, tooth, thyroid, skin. A clinician should confirm the list (`SPEC_ALSO`).
- In an SOS without your location, the app says "call 112 and say where you are", also after a service answers. The Location row leads to the setting that is off, in Privacy or on the phone.

**Home and vitals**

- A Vitals row that is always there.
- The next visit with its date and "video", "by phone" or "in clinic".
- Average, lowest and highest of the last 14 readings, and which device they came from. For blood pressure, the average of both numbers and the range of the top one.
- The A1c recheck with its due date on the glucose page. The date of the weight goal.
- A screen reader says that there are new notifications.
- Meal plan and Vitals are found in search.

**Records and sharing**

- The date and the lab's own word on every flagged result in the list of lab reports. The next vaccination date in the list.
- Who reviewed a lab report, and its reference number.
- The hospital of the doctor you share with.
- The day of a confirmed visit in Activity.
- Consent: every dated opening, and "Not verified" when a person is not in the doctor register.
- What ABHA stands for, in English and Hindi.

**Doctors and visits**

- Filters on the page of one speciality.
- Rating, distance or years in the row when the list is sorted by it. The filter sheet opens on what is in use.
- Your own picture before you join a call and when you test the camera.
- How long a chat answer takes, before you pay.
- Translation between Hindi and English in a video visit, with a Hindi caption (sample).

**Medicines and pharmacy**

- Doses taken in the last 14 days, with a bead for every day and the missed days by name.
- A dose can be logged when the count is at zero. "Running low" in words.
- The Pharmacy row when nothing is low. Prescription history under Past medicines.
- Reminder times and notes in the review of a new medicine.
- The maker of a generic medicine. How much is left of each medicine in the refill list.

**SOS, account, clinic, landing page**

- Share your location without starting an SOS. Date, time and status on your own past requests.
- Which medicine tiers the insurance covers: Insurance, "Show my card".
- Clinic queue: who has not arrived, and who has not paid. "New" on a new medicine. A diagnosis can be "suspected".
- Landing page: the section menu on a phone, and footer links to Family and Questions.

## Moved one tap deeper

| What | Where it is now |
|---|---|
| Meal plan (was a tile on Home) | Glucose, Weight, search |
| ABHA, body map, medicines, steps, heart rate and BP tiles on Home | Vitals row, tabs, You, search |
| Small line per vital | The page of that vital |
| All vitals (was a ring on Home) | Records, "Vitals", and "Your health", plus |
| BMI | Weight, and Body map, Digestive |
| Counts per record group, who opened what | Spoken labels, and You, Privacy, "Who saw your records" |
| Download PDF, talk to a specialist about a result | Lab report, More |
| All 23 body parts as a grid, search, about the scores | Body map, "All 23", and the note on the page |
| Doctor's degree, college, council number, languages | Doctor page, "About and training" |
| Search on the page of one speciality | Doctors, Search |
| Cancel and refund rules, fee table, order number | Payment, "Fees and refunds" |
| Invoice, add to calendar, help | The visit, More |
| Directions, message, book again | Buttons on the visit |
| Captions, chat and translation in a call | Call, More |
| Food, course length, notes for a new medicine | The food row and the length row of the new medicine |
| Update the count, reminder times | Medicine, More, and the Reminders row |
| Tags, generic offer and saving per line | Refill list, generics sheet and bill |
| Slots, payment methods, seller details | Pharmacy checkout, one row each |
| Case number, attempt, crew level, data sent | SOS, Details |
| "Shown to responders" switches | Medical ID, "Shown in an SOS" |
| Kinds of record, purpose, number of openings of a consent | The consent |
| KYC, born, gender, enlarged ID code | ABHA card and profile |
| Insurance member and group number, download | "Show my card" |
| Hospital, reference and steps of a claim | The claim |
| Data kinds, recipients, keeping times | Privacy notice, one row each |
| Conditions, last visit, live transcript at the clinic | Consultation, two folds |
| Registration number on a prescription | Sheet before signing |

## Fewer words (28 Dec 2026)

Every screen now shows first and tells second: 45 words at most, 60 where someone gives consent or a dose is checked.
Nothing a person can do was removed. The words went to one of three places.

**A picture says it, a screen reader still speaks the full sentence**

| Was a sentence | Is now |
|---|---|
| "Twice daily", "Morning, evening" | A day of sunrise, sun, sunset, moon with the number of tablets under each |
| "12 of 14 doses", "Ends in 22 days", "of 60 left" | A ring that is that full, with the number in it |
| Who gets what, from whom | Two faces or places and the thing on its way between them |
| "It has not been answered yet" in an SOS | The ring round the control room is half full, in amber. "Not confirmed" stays in words |
| Steps of an order, a claim | Stations on a line. On the way to you: a scooter between the shop and your door, and the "Every step" fold |
| Steps of a past SOS | A line with two words and a time for each |
| Dates in lists | A calendar leaf |
| Kinds of record, places, body parts, symptoms, ways to pay | Our own objects, a word under each |
| Everyday word and doctors' word of a speciality | The everyday word. The doctors' word is spoken, searched, and shown in search hits |

**One tap deeper**

| What | Where it is now |
|---|---|
| The 14 days of a vital in one sentence | "In words" under the readings |
| Lab, pharmacy, doctor and amounts in Activity | The page each row opens |
| Time of each view of your records | The sheet of that person and day |
| Three numbers of the chosen body part | The page of that part |
| Step names and full times of an order | "Every step" |
| Which medicines need a prescription, pharmacist and licence | A fold on the refill list and in Pharmacy |
| Phone numbers of emergency contacts | A tap on the face. The call key is still there |
| Names of allergies, conditions, medicines for responders | Medical ID, behind the sheet that shows how many |
| Payment brands, how the fee is split | "Pay with", "Fees and refunds" |
| Doctor's about text | "About and training" |
| Exact items of each kind of data at sign-up and in the privacy notice | The sheet behind each object |
| Provider, steps, claim number, type | The claim |
| Who approved, scope and record dates of an emergency consent | "What you approved" |
| Why an ABHA helps, created on, born, gender, state | "What it does", "Details" |
| What the law keeps after an account is deleted | "What this means" |
| Clinic: age, fee, how a visit was booked, notes, vitals, tests | Sheets on Today and in the consultation |

**Gone, because something else on the screen already says it**

Helper lines that explain a control ("Tap to correct"), headings that repeat the title, "On this phone" under "Report saved" on Notifications
(still in Activity), the total of places that see your record (the rings show them), the fourth medicine under "Next to run
out" (behind All).

**Shorter wording to be checked**

- A clinician: "Emergency? Call 112" in payment and chat, the plain words for how a medicine is taken, the lines on each body part, the order on the Medical ID.
- A lawyer: consent to a video visit, consent at sign-up, the purposes and the lines "If you stop later, what was seen or saved can’t be taken back" and "What was seen or saved can’t be taken back", the NHA consent when an ABHA is made, delete account, complaints, and what a nominee can do.
- A Hindi reader: the Hindi of consents, sign-up, the privacy notice, the day 3 check-in (its 112 line first) and who can see your record.

## Left out on purpose

- **Overall health score, 82 of 100.** Nothing says how it is worked out, and it reads like a medical verdict. Scores per organ are still in Body map, with an explanation.
- **Eleven more languages.** The choice only showed a message. English and Hindi work. The landing page says the others are planned.
- **A Home page for a family member.** Family opens the records they share with you.
- **Longer access than was asked for** in a consent. You can give the same or less.
- **Recipe and grocery rows** on the meal plan. They did nothing and belong to MyFoodCraving.
- **Claims nobody can prove yet**: "encrypted", ABDM Compliant badge, certificates, "under 3 minutes", "2 lakh+ facilities".
- **Clinic tabs Patients, Desk and Me.** They only opened Today.
- **Repeats**: green "Normal", "Active" and "Verified" badges, second buttons for the same thing, tips such as "on pace", percentages without a use such as "Profile 75% complete".
- **Landing page**: footer links without a page (privacy policy, terms, careers, press, blog, social), the sections that said the same twice, "caregiver access" in the Family plan, and small facts the app does not show.

## Not in any version yet

Skip, snooze or undo a dose. A check for medicines that do not go together. Cancel or return a medicine order.
One lab value over several years. A call by tapping 108 or 102. A list of saved doctors. Gynaecology among the specialities.
What to do after a very high or very low reading: a clinician has to set the limits and the words.
At the clinic: marking a patient as arrived or a fee as paid, and a list of patients.
The full legal text of the privacy policy and the terms: a lawyer has to write it.

## Everything that was kept, by screen

### Home, search, vitals

- **home**: Your health, all topics; Next dose, one press; Overdue dose in red; Dose review before saving; Offline dose not saved; Doses taken today, 2 of 7; Doses with times (sheet); Late dose still loggable; Every vital outside its target; Next visit opens; Unread mark on bell; Open notifications; All caught up state
- **notifications**: All five messages and the morning brief; New ones stand out; Open what it is about; Mark one as read; Mark all as read; Time of each message; Consent end date
- **search**: Records, doctors, medicines; Specialities and body map; Search by doctor or hospital; Results in groups; Narrow to one kind; Widen to everything; Clear button; Recent searches; Six quick shortcuts; Nothing found state; Opens in caller's scope
- **vitals**: Six vitals with values; Out of target stands out; Weight and steps goals; Open one vital; Log a reading (asks which)
- **vitalDetail**: Current value on dial; Above or below target; 14 day chart; Target band on chart; Four last readings with times; Link to the body part it belongs to; Log a reading; Blood pressure takes both numbers; Impossible numbers are refused; Saved message
- **activity**: All eight events; Newest first, by day; Open what happened; Who saw your records
- **app shell**: Five tabs with SOS; Dark theme switch; Messages with a link; Back returns as left; Sheets close with Escape; Offline line, try again; Loading, slow, cancel; Error and permission states; Last synced, refresh; Offline and theme demo switches

### Records

- **ehr**: Add a record; Search records; Eight record groups; Records by body part; Newest result with flag; Shared with Dr. Rao; All activity; From ABHA with count; Link ABHA when unlinked; Check in at a counter; Kept in this app; Last synced and Refresh; Offline bar with retry; Loading state
- **catDetail**: Sort newest first; Sort A to Z; Share whole category; Open lab, vital, record; Borderline, low, pending flags; Add a record
- **recGroup**: Categories with counts; Total of the group; Newest records with dates; From ABHA or app only; Medicines open medicine list; Add a record
- **recordDetail**: Category, title, source, date; Status of the record; Alert colour for allergies; Share with a doctor; Download PDF
- **labDetail**: Lab and collection date; How many to ask your doctor about; Worst value on the dial; Value, unit, target in words; Flagged values first; Talk to a specialist; Share with a doctor; Download PDF
- **upload**: Camera, photo, file; File types and limits; Hospital or lab by ABHA; Find another facility; Apple Health sync, says what comes over; Camera blocked with ways out; Progress and cancel; Upload stopped, try again; Reading failed, try again; Possible duplicate, seen without scrolling, open or keep; Unsure values with reason; Correct or leave blank; Page number per value; See the original; Change the category; Drafts never count to scores; Save original only; Discard; Saved, see the record
- **share**: Choose one of three doctors, with the hospital; 24 hours, 7 or 30 days; View only, no download; Stop any time warning; Offline, nothing shared; Link to what was shared
- **accessLog**: Who and what was seen; Organisation, date and time; Which consent allowed it; Emergency access marked; Report an entry; Manage consents
- **anatomy**: All 23 parts with scores; Search parts; No match, clear search; Parts to watch; What scores are made of; Not a diagnosis note
- **organ**: Score of 100; Watch state and explanation; Key values; Linked records; All tests; Share summary, now with recipient; Track this part; Talk to a specialist

### Doctors and visits

- **doctors**: search field opens search; shortcut to appointments; first available doctors listed; all doctors link; all specialities link; suggestions from own records; fee and next time
- **docResults**: visit type filter; five sort orders; fee limit slider; available today switch; verified only switch; minimum experience slider; minimum rating choice; gender choice; qualification choice; six languages choice; live result count; clear all filters; loading and slow state; offline with last results; error keeps filters; no match with reset; unverified doctors marked
- **specialties**: search specialities; most booked first; all 30 specialities; pharmacy shortcut; emergency opens SOS; no match message
- **specialtyDocs**: all doctors listed; available today view; top rated view; count available today; empty state
- **docProfile**: rating, patients, years; video and clinic fee; hospital and distance; registration number; date registration checked; council in fold; HPR ID in fold; degree, college, year; focus areas; languages in fold; about text; save doctor; message doctor; booking blocked if unverified
- **pcpPicker**: search by name; search by speciality; pick main doctor; purpose explained; confirmation message
- **booking**: four visit types; duration by type; fee by visit type; clinic name in person; days with full marked; times with AM PM; India time stated; clash blocks booking; open clashing visit; chat not for urgent
- **payment**: fee breakdown and total; UPI, card, netbanking; pay at clinic; consent to remote visit; registration number shown; emergency 112 note; free cancel two hours; no-show full refund; invoice to records; one order, one charge; slow bank message; cancel payment attempt; failed payment retry; was I charged check; help with order number; offline blocks paying
- **bookingDone**: doctor, type, time; amount paid; clinic payment wording; view appointment; go home
- **appointments**: upcoming and past; next visit in front; join the call; directions; message doctor; join window times; open any visit; empty state
- **apptDetail**: date, time, type; join the call; directions; test camera and mic; share records; check in with ABHA; how to prepare; move visit; cancel with refund rule; add to calendar; save invoice; get help; message doctor; visit summary; prescription; book a follow-up
- **prejoin sheet**: everything off at start; camera and mic switches; permission messages; blocked camera guidance; no microphone guidance; separate recording consent; join without camera; offline retry; leave without joining; who sees your camera picture; visit time
- **video**: check before any call; mic and camera keys; call time and state; recording start and stop; live captions; chat during call; weak connection offer; sound only and back; reconnect with held slot; leave while reconnecting; could not connect retry; end call
- **chat**: reply hours and deadline; emergency note with SOS; book urgent video; sent and read words; failed message retry; send photo; send lab record; send PDF; keeps draft offline

### Medicines and pharmacy

- **rx**: Running low list first; Order refills button; Active medicines list; Open one medicine; Add a medicine; Share taken, last 7 days; Seven day dose beads; Past medicines list; Pharmacy link (when something is low)
- **rxDetail**: Count left of total; Schedule and prescriber; Refills left; Doses taken, last 14 days; Log a dose; Correct the count; Refill alert level; Reminders on and off; Reminder time and days; Add, name, remove reminder; Generic saving and review; Order refill, offline refusal; Mark as finished; Delete (now asks first)
- **take-a-dose sheet**: Patient and medicine name; Amount, strength, form; Route and device; Due time; Edit time taken; Not recorded blocks logging; Offline, retry logs once; Saving state; Cancel without change
- **generic switch review**: Current against proposed product; Pack and price; Strength, form, route, device; Blocked without approval record; Prescriber must approve message
- **rxNew**: Name and form; Search all 18 forms; Strength with unit check; Active ingredient; Prescribed by; Times of day; Every X hours or minutes; As needed; Food timing; Course length, first day; Count and refill alert; Review with Edit; Answers kept between steps; Errors scroll into view; Cancel
- **dietSheet**: Hand off to MyFoodCraving; What is shared, listed; Free and linked; Not now
- **pharmacy**: What is running low; Live order link; Order refills; Upload a prescription; Search medicines; Nearby pharmacies and map; Order history; Pharmacist check notice
- **refillCart**: Due items ticked; What is left of each; Order more medicines, not due yet; Pack size and price; Cart total on button; Prescription needed notice; Generic swap and revert; How switching works; Step 1 of 3
- **pharmacyPick**: Delivery or pickup; Price per pharmacy; Delivery time; Pickup distance and time; In stock confirmation; Branch and rating (chosen one); Preselected pharmacy kept
- **pharmacyCheckout**: Home or office address; Delivery slots; Pickup branch and code; Items with prices; Edit goes to cart; Bill with fee and benefit; UPI, card, cash; Seller, licence, pharmacist; MRP and Schedule X note; Approve in UPI app; UPI timeout and retry; Offline, nothing charged; One reference, no double charge
- **orderDone**: Prescription being checked; Planned time or pickup; Amount paid or due; Item count; Order reference; Track or go home
- **orderTrack**: Status and expected time; Steps with times; Rider and vehicle; Call the rider; Delivery code; Pickup code and steps; Items, prices, total; Invoice; Get help
- **orders**: Past and live orders; Total and status; Open an order; Order refills again

### SOS and Medical ID

- **sos**: Hold 3 seconds to send; Let go to cancel; Keyboard and switch confirmation; Confirm sheet before sending; Call 112 button; 108 and 102 numbers shown; No help confirmed until answered; Offline warning, call 112; Medical ID row, blood group; Contacts row with count; Location state shown; Past requests button; Demo sends nothing note
- **sosPending / sosActive (same screen in both)**: Sending state; No answer yet, time waiting; Service answered state; Request not sent state; Offline state; Call 112 always in reach; Try again after failure; Send emergency SMS; Share location after failure; Service name when answered; Crew, vehicle, minutes stated; Estimate is not live tracking; No crew known yet; Contacts not confirmed, opens Contacts; Attempt number and time; Connection and location rows; Data sent and accepted; Cancel sheet with warning; Call 112 while cancelling; Keep the request open; Outcome saved to history; Answer simulator, four outcomes; Old answer cleared on retry
- **contacts**: List with name, relation, phone; Who is called first; Call each contact; Add a contact; Goes with every SOS; New: change or remove contact
- **addContact**: Name and phone fields; Seven relations; Called first switch; What they receive note; They confirm by text; Field checks before saving
- **medical**: Name, age, sex; Blood group; Allergies; Conditions; Current medicines with dose; Height and weight; Four hide or show switches; ABHA number; ABHA card or Link ABHA; Emergency access link; Edit Medical ID; New: call main contact
- **editMedical**: Eight blood groups; Add and remove allergies; Add and remove conditions; Height and weight; Medicines list link; Shared in every SOS and emergency access; Save Medical ID; New: unsaved changes warning
- **incidents**: Own attempts and own test alerts apart from samples; Date and time on samples; Open one request; Run a test alert; Nobody is told note
- **incidentDetail**: Date and time; Outcome sentence; Timeline in short words, full words in Details; Simulated or tried label; No data shared note
- **abhaEmergency**: Off until turned on; Switch never turns on alone; Four items, read only; 24 hours, 7 days, date; Past date refused; Refused when offline; Told and logged each time; Cannot recall what was seen; Turn off at once; Settings log on phone; Consent history link; Hindi text, now more complete
- **emergencyAuth**: Active or ended state; Time left and exact end; Patient, approver, hospital, doctor; Purpose, scope, record dates; Start time; How often opened; Hospital gets data, not you

### ABHA

- **abhaHub (linked)**: ABHA card with QR; English and Hindi switch; Check in, Scan and Share; Linked records; Hospitals and labs; Children; Consent with waiting count; Emergency access; ABHA profile; Call ABDM helpline 14477
- **abhaHub (not linked)**: Reasons to have ABHA; Create or link button; Free, from NHA; Unlink returns here
- **abhaCreate**: Aadhaar, mobile, licence, PAN; Link by number or address; Number format checks and errors; NHA consent before sending code; Masked destination of code; 10 minute code expiry; 3 tries, then locked; Resend after 30 seconds; Nothing linked until verified; Choose address, 3 suggestions; Address available message; Number hidden until asked; Sign-in and sign-up endings; Demo code in fold
- **abhaCard**: Name, number, address, QR; Show or hide number; Big QR for the counter at once; Brighten the screen; Download the card; Born, gender, identity check; Created on and with; Manage ABHA link; English and Hindi switch
- **abhaProfile**: Name, address, born, gender, state; Show or hide number, mobile; Link new records switch; Change mobile; Unlink, deactivate, delete ABHA; Download ABHA card; Switch ABHA address
- **abhaConsent**: Requests, Active, History tabs; Waiting count on tab; They see nothing until you approve; Kinds of record as objects; End in words; Empty state per tab; History state and date; Receipt with purpose, organisation
- **abhaConsentReq**: Who, type, organisation; Purpose in plain words; Switch each kind of record on or off; Record dates, now truly editable; Shorten access time, shown on the Approve button; View only, ends by itself; Registry check or Not verified; Deny and Approve, same size; Decide later button; What stopping cannot undo; Report this request; IDs and raw request; Offline: nothing changed; Request gone state; Hindi wording throughout
- **abhaConsentDetail**: Kinds of record and dates; Ends when, view only; Times opened, access log; Date consent was given; Registry check line; Stop sharing with confirmation; What stopping cannot undo; Report misuse; Consent ID, registration, signature; Raw consent link; Offline: sharing not stopped; Receipt link after stopping
- **abhaScan**: Camera with flash; Where the code is found; Consent before sharing profile; Exactly what is shared; Only profile, no records; Token, counter, queue, wait; Records will link note; See linked records; Offline refusal
- **abhaRecords**: New this week, earlier; Open each record; Refresh with fetching line; Original stays with provider; Link another facility
- **abhaFacilities**: Name, records, last updated; Facility details with city; See records; Unlink a facility; Link nearby facility; Scan facility QR; Empty state
- **abhaDependents**: Child list, create ABHA for a child; Create ABHA for child; Newborn or under 18 papers; Parent or legal guardian only; No adults here, why; Becomes theirs at 18, years left as a ring
- **consentArtefact**: One sentence summary; Kinds, dates, end, access; Signed or unsigned; Raw FHIR record, under For developers; Copy and download; No longer available state
- **abhaEmergency (in screens_abha_extra)**: Off until confirmed; Four readable items; 24 hours, 7 days, custom; Offline refusal; Change log and history link; Logged, notified, no recall

### Account, privacy, help

- **splash**: Create an account; Sign in to existing account; One line on what it does
- **sign-in and sign-up sheets**: Continue with ABHA; Link existing ABHA at login; Continue with Google; Continue with Apple; Sign in by email link; Wrong email message; Link sent, 10 minutes; Resend with 30 second wait; Change email; Not signed in yet warning; Terms and privacy links
- **confirm (number, consent, code)**: Name and verified email; Seven country codes; Phone checks and errors; Number prefilled from ABHA; What we collect, four rows; Exact items per row; Full notice link; 18 or older tick; Under 18 guardian note; Health data consent tick; Optional health tips tick; Nothing ticked beforehand; Warning when ticks missing; Terms and complaint links; Six-digit code, paste works; Ten minute expiry, three tries; Resend and change number
- **profile**: Name and masked phone; Edit your details; Medical ID; ABHA or link it; Emergency contacts count; Insurance; Main doctor; Family and sharing; Privacy; Notifications; Reminders; Devices; This phone; Language with current value; Dark theme switch; Help; Sign out; Laws and rules list
- **account**: Name, phone, email; Birth date and sex; Address; Save (now also checks fields)
- **family**: Records shared with you; View only and end date; Nominee roles, active and idle; Consent time left; What a nominee can do; Nominee never sees records
- **familyMember**: Who shared, what, since when; Exact end date and time; Look only, she can end it; View shared records; Back to your profile
- **sharedRecords**: Four shared records; Medicine list; View only note, always visible; Scope note; Back to your profile
- **emergencyAuth**: Active or ended state; Exact end time; Patient, nominee, hospital, requester; Purpose, scope, date range; Access count log; No access for you warning
- **insurance**: Cover left, used, renewal; Claims that need you; Cashless hospitals; Plan, member and group number, medicine tiers; Download card
- **claims**: Total claimed this year; Status and amount per claim; Step timeline with dates; Reference, type, NHCX; Upload the prescription asked for; Cashless pre-approval; Reimbursement with bills
- **notifPrefs**: SOS always on; Test results; Medicine reminders; Visit reminders; Shared record activity; Health tips; Product news
- **language**: English; Hindi (consents, notices, the visit pages and this page)
- **privacy**: AI assistants; Face ID lock; Location in SOS; Anonymous research, asks first with what and how long; Usage data; Access log; Data rights; Export all data; Stop all sharing, with warning; Sign out other devices; Delete account
- **helpCenter**: Search questions; No match message; Four topics; SOS note, call 112; Chat; Ask for a call; ABDM helpline 14477; Make a complaint
- **supportChat**: Four starter topics; Same prepared answers; Topic carried from other screens; Type and send; Attach a file; Help link
- **compliance**: DPDP, ABDM, telemedicine, pharmacy; NHCX, consumer rules, CERT-In; GDPR, HIPAA, ISO, SOC 2; FHIR, WCAG; Plain sheet per rule; Link to where it applies; See a consent record; Access log, rights, complaint links
- **privacyNotice**: Eight data kinds with reasons; Exact items collected; Who receives it; How long it is kept; Links to rights and complaint; Hindi switch; Terms in short; Notice version and law
- **dataRights**: See what we hold; Send full summary, 7 days; Download my data, 2 days; Correct or update; Withdraw a consent; Choose, change, remove nominee; Erase my data; Requests with reference and date; Notice and Make a complaint
- **delete account sheet**: What is erased; 14 days to change your mind; What the law keeps; ABHA stays yours; Download first; Tick before delete; Reference and erase date
- **grievance**: Officer details (still placeholders); 24 hours, 15 days, 90 days; Write your complaint, in the chat; Email the officer; Six bodies to go to next; 14477 and 1915; Never affects your care

### Tracking, morning brief, research

New on 28 Dec 2026, from the plan. All readings, targets, studies and doctors in them are samples.

- **brief**: Last night on the dial; Up to five lines for today, each opens its page; Three quick questions; Opens from Notifications and at 7 AM
- **briefAsk**: One question at a time; Skip any, a skipped answer never counts as fine; Change answers later
- **track**: Every topic with its state; What needs a look comes first; Log a reading; What to track; One page for your doctor. Opens from Home, "Your health"
- **trackTopic**: The measure on top against its target, and whose target; The others with their age; What was never tested
- **measure**: Last value against the goal; 14 nights; Average; Where it comes from; Reminders
- **trackPlan**: What a doctor asked for; What you chose; What comes by itself; Find any measure by name
- **reminders**: Morning brief, fasting sugar and your week, each with a switch; Medicines on one line, a tap opens every time with its switch; Quiet hours; Test on this phone. Opens from You, Settings, and from the reminders of a medicine
- **sources**: Each device and when it was last seen; Which one counts when two do, and you can change it; Add a device or a file. Opens from You, Settings, "Devices"
- **todo**: Steps with who asked and until when; Tick off; Book the next one
- **weekly**: Doses, sleep and steps of the week; One change for the next. Opens from Reminders
- **doctorView**: Three numbers, the line, what to talk about; Share this page only, with an end date
- **dxPatientTrack**: The same page at the clinic, allergy on top; Shared until. Opens from the face on Today
- **research**: New studies that fit; Safety notices for your medicines; Matched on the phone
- **researchDetail**: How sure it is; What it found; Studies, people, how many from India; What is not known; Who checked it; Ask your doctor
- **aiAccess**: What an assistant can read and until when; Every read listed; Stop access, the same switch as in Privacy; Connect one. Opens from Privacy
- **onPhone**: What works on the phone alone; Speech to download; Backup only if you say yes. Opens from You, Settings, "This phone"

### Clinic and landing page

- **dxToday**: Date, seen, waiting counts; Replies need you, reasons; Open follow-ups; Queue with times; Reason for each visit; Start current visit; Add walk-in (now works); Two working clinic tabs
- **dxConsult**: Allergy warning on top; Name, age, sex; Recording timer, pause added; Recording consent line; Audio deletion note; Transcript with key words; Last visit, HbA1c, BP; Conditions, current medicines; Stop and draft prescription
- **dxRx**: AI drafts only your words; Diagnosis, choose or add; Medicines, dose, timing, days; Dose change must be confirmed; Allergy name check, stricter; Tests in 3 months; Advice line; Next visit and reminders; Edit every line (now works); Sign, registration number; Signed and sent; See it as Sunita
- **dxInbox**: Needs you, Routine, Done; Possible red flag first; Original words and translation; Why it was flagged; Call patient; Offer a visit today (calendar key); Open the chat to write or advise (message key); On track, refill approval; AI never advises note
- **pxBook** (was a WhatsApp chat): The clinic's booking page on the website, no account; Three free times; Name and phone only; Booked with fee; Pay with UPI button; Share records, asked after booking, withdraw any time; Cancel; Hindi switch
- **pxChat** (was a WhatsApp chat): The clinic's chat in the app; Day 3 question, three answers; Reply passed to doctor; 112 danger-sign warning; Doctor offers 12:30; Accept or another time; Doctor's side of chat
- **pxVisit**: Medicines with timing; Reminder switch per dose; Next visit date; Tests in 3 months; Log fasting sugar; Day 3 check-in; Hindi switch (now works); Download prescription; Signed by doctor
- **pxCheckin**: Better, same, worse; All six symptoms; Free text; 112 row with a call key on every step and after sending; Hindi switch; Send to doctor
- **pxConsent**: Who can see what; Purpose, end, last used; Change what is shared; Withdraw (now both places); Reminders consent switch; Improve EMD, off by default; Access log link; Hindi switch
- **Landing page**: Hero and coming soon; SOS, body, records, doctors; Medicines and privacy sections; Medical ID, family, insurance; Steps to start; Three plans, same prices; All six questions; Emergency number, medical disclaimer; Light and dark switch; Title, description, share tags; Skip link; No dead links left
