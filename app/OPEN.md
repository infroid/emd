# Still open

What a person has to decide or check before real patients use the apps. Clinical words and limits in the code are drafts, not advice. Take a line out when it is settled.

## Not real yet

- The server is pretend. Readings, doses, reminders, stock and an unsent SOS are kept in memory and are gone after a restart.
- How often each part of the patient app was opened is counted on the phone, for the order of the menu on Home. It is not sent, not in the cloud
  backup of Android, and deleted at sign-out. For the lawyer: whether the privacy notice has to name it.
- The copies for when there is no internet are in memory too. The real ones have to be locked with the key of the phone, filled in the
  background, and wiped when the person signs out.
- The desk without internet: lists, calls, tokens and cash go on in memory. Still to build: the lists of today loaded at the start of the day and
  locked with the key of the device, a block of token numbers and patient ids kept free for each desk so that two desks never give the same one,
  sending by itself when the internet is back, and what happens when the server says no to something that was done without it.
- The lock and the PIN: wrong tries are counted in memory and start again after a restart. The server has to count them and end the seat.
- Papers of an admission that are brought later are kept on this device until the bed is given. They belong to the request on the server.
- The day end of a hospital desk does not count what its tokens still owe. That of a clinic does.
- The register of the pharmacy has no address of the doctor yet, because no order carries one.
- No notification rings: medicine and measurement reminders, the morning brief, red flags for the clinic, and what a carer is told (a dose that
  is not marked, an SOS).
- A carer gets the day of a person only while that person has the app open. The real app has to send it in the background too.
- "Who saw my records" lists openings of records only. A carer's last look is shown on their page. The server has to write down every look.
- Played by the pretend phone (`emd_core`, `PhoneTools`): sign-in with Google, Apple or a passkey, camera, files, microphone, location, calls, health data, video.
- Files of the staff apps (a list of patients, a licence, a missing paper of a claim): the browser gives name and size, nothing is read or sent,
  and every list has the same 412 lines in it. The server has to look at the file itself: kind, size, viruses, and who may open it. On Android
  the choice of a file is played until a plugin does it.
- Staff sign-in, seats and roles are played on the phone. Which screens an app holds is only what is shown: the server has to refuse the same.
- Which place a person works at is chosen on the phone and forgotten after a restart. The real app lists the seats a clinic or hospital gave them;
  only "My own practice" and "On my own" may be chosen freely, after the registration number was checked.
- Visits by video, voice and chat are switched off (`remoteVisitsProvider`, build with `EMD_REMOTE_VISITS=true`): no staff app can take one yet.
- The code of the clinic, the queue of a visit and the web page behind a token are played: the desk of the staff app and the patient app do not
  know of each other. The real link of a token needs a long random code and ends with the day.
- A visit at home has no kind in the contract yet (`VisitKind` is in person, voice, video, chat), so the patient app cannot ask for one and does
  not show who comes. The fee, the message to a contact or team, and the call to the ordering doctor are played.
- The four staff apps are built for the web and for Android phones, with sample data. The Android files carry a test signature, so they are not for a store. iPhone still needs a scheme for each.
- Made up without a contract: visits at home, front desk, set-up, owner, ward, theatre, lab, scans, pharmacy, billing, claims, store, hospital manager, head office and EMD's console. Each lives in a `SampleDesk` in its feature.
- One record for each patient (allergies, medicines, prescriptions, reports) is joined on the phone (`shared/records.dart`). The server has to hold it, and
  has to check doses itself: it does not get the weight of a child yet, so only the app stops a dose that is too high. An "Unknown man" cannot be
  given a name after the signature yet.
- A paper that ended a stay cannot be corrected yet (`features/patients/ended_stays.dart`).
- The chart of a bed is emptied on the phone when a patient has left. The server keeps it with the patient. How much of a medicine was given is added
  up from midnight: the server has to look back 24 hours. The number that "Call the doctor" dials at a home is a sample.
- Nothing leaves the app: no claim goes to an insurer or NHCX, no order to a supplier, no payment, no machine or printer is connected, no register is looked up.
- The log of the owner is written on the phone, in the same step as the act (`Busy.attempt`), and is gone after a restart. The server has to
  write it, and nobody may change it there.
- The code of an invitation (`invites.dart`) is made on the phone. The server has to make it: long enough, for one person, ended after some
  days, and with a limit on tries.
- A place that is started at the door (clinic, hospital, branches) becomes the sample place: the name that was typed is not shown later.
- A rule of head office and a limit at a desk do not know of each other yet: a new discount rule changes no desk.
- The clinic's web pages are drawn in the app; the real ones are plain web pages.
- Faces stand in for photos. The application id `com.easemydisease.*` is a suggestion.

## Clinician

- The pictures of the body: 27 objects (`design-system/art/set_anatomy.py`). They follow the plates of Gray's Anatomy (1918) where one is named,
  and what is commonly drawn elsewhere. No clinician has looked at them yet.
- The body in 3D (`packages/emd_body3d`), woman and man, seven views, each part in a simple and in a true form. Shape and place follow BodyParts3D
  and the Human Reference Atlas. About 130 parts are drawn by us, and those come first: the list, riskiest first, with a question for each line,
  is in `docs/findings/body-accuracy.md`. Then: the colours and fine skin of all true parts, whether the simple organs are too simple somewhere,
  his bones and muscles fitted to her, the borders of the smaller parts, whether the outer sex organs are right and kindly worded,
  the plain names of all parts, what is left out, what only shows when asked for, and whether showing the last measured pulse as a beating
  heart can mislead.
- Which part of the 3D body stands for which part of the records, and the other way round, such as the thyroid for "Hormones" and any bone for
  "Skeleton" (`apps/patient/lib/features/records/body_places.dart`).
- Limits: above and below which a typed reading is refused, all sample targets, a goal that is too low, height and weight.
- Dangerous readings: the published limits, mostly Indian, what the page says to do, and six questions are in `docs/findings/warning-limits.md`.
  The numbers are in `limits.dart` of emd_core. No clinician has looked at how the app uses them.
- A dose counts as "not marked" an hour after its time (`missedAfter`), and a carer reads "Ask first. It may be taken." Both the hour and the
  words, and whether some medicines need a shorter time.
- The scores out of 100 for parts of the body. The server leaves `score` and `state` out until a clinician has approved how they are worked
  out, so the app shows the values of the lab only (`MockSwitches.scores` shows them in a test).
- Which lab results count as "needs a look", and which reading belongs to which body part.
- The order of "To look at" on top of Your health, and when its key on Home lights up (`needLook` in emd_core): a dangerous reading first, then
  the person's own readings that lie furthest past their target, then values of the lab, then check-ups that are late. An old reading and a late
  dose do not light it up.
- What counts as better or slipped in a week: three values in each week, a change of 1.5 percent.
- Medicines: the tables of forms, units and ways to take (`medicine_forms.dart`), the usual times 8 AM, 1 PM, 6 PM, 9 PM, whether the first day starts with the next dose, inhalers and injections counted by one for each dose.
- Reminders go off when a medicine is marked as finished, and stay on after a course that was not.
- The allergy families, brands and doubles in `medicine_check.dart` (staff apps) and `allergy.dart` (patient app). The list of the patient app knows
  only the penicillins, that of the staff apps eight families: one list for both is still to come. Every line is a sample. What is not on the list is called "not checked".
- Words of danger in the searches (`warning_words.dart`, patient app): which ones bring "Call 112" and SOS, which bring Tele-MANAS 14416 first
  ([Health Ministry](https://dghs.mohfw.gov.in/national-mental-health-programme.php)), what is missing, and the words of both notes.
- Which speciality a complaint leads to (`searchWords` in `contract/fixtures/doctors/listSpecialities.json`), for example piles to gut and surgery.
- The meal partner: which allergies are left out because they are to a medicine, and which medicines change a diet (`_allergyToMedicine` and
  `_dietMatters` in the pretend server). Whether asthma has to go along at all.
- "Running low" begins 7 days before the end, unless the person chose another number. And the question before an extra dose ("That is more than your plan").
- **The highest doses for a day, for adults and children, and the names that the check knows.** Published numbers from Indian sources, 14 medicines:
  [`dose-limits.md`](../docs/findings/dose-limits.md), with six questions at its end.
- For children: the growth ranges, which vaccine is due when, and that no dose is worked out from the weight.
- A dangerous result: which values count, and what has to be done before it leaves the page.
- The doctor's note in plain words (`VisitNote`): who writes it, who checks it, and the line "Go to a hospital".
- **When the staff apps call a doctor, and how soon a medicine "as needed" may be given again.** Nobody has confirmed the numbers. They follow
  Indian sources, line by line with what is unsure: [`warning-limits-staff.md`](../docs/findings/warning-limits-staff.md). First the limits for children.
- On the ward: the first check of a new patient, fluids, what stops an order.
- The day 3 call: what the desk says when somebody is worse, and when it says 112. Today the 112 sign stands on every call of somebody who got
  worse, those calls come first, and the doctor has them at once.
- Check-in: the symptoms, the words around 112, and what makes and closes a red flag.
- What it means for care when a person hides allergies, conditions or medicines in an SOS.
- Small lines taken off the patient screens, if one of them has to be there: "Keep it exact" over the Medical ID, "From your labs and papers" beside
  "Not a diagnosis", "Exactly as on the paper" where a value is corrected, "Log each dose. We count what is left" for a medicine as needed, and how
  many of the last 14 readings are inside the target, where the change of the week is said instead (the drawing shows both).
- Which check-up is due when, which speciality does it, and the weekly tasks offered to everyone.
- Ward: the times of the round (8 AM, 1 PM, 6 PM, 9 PM), that a new order gives its first dose at once and the next one not before half the usual gap,
  what "late" means, both scans before a dose, and what a handover must hold (today: what is off, called, not given, due, new, and the shift check).
- Machines: a late check keeps every machine out of use until somebody has written down that it passed, and then for 365 days (90 after a
  repair). Which checks really stop a machine, how long each holds, and who may say so.
- Who can stand in for a nurse: today somebody of the same ward with 11 hours of rest. Who is trained for which ward is not known to the app.
- Theatre: the three stops and their lines. Which lines may be answered with "Not needed" (today antibiotic, scan, side). Who may go on with one of them missing.
- Visits at home: which work needs a doctor's order (today injection, drip and blood sample), the two checks before "Given", the usual ranges
  outside a ward, that the nurse stays until a doctor has answered, who else may be told (today 112, or the patient said no), when a value that is off
  but not dangerous can wait, and what may be left out with a reason.
- Lab: tube order and handling, which tests share a tube, usual ranges (samples, for grown-ups only, none for children), which values call a doctor at once, what may be signed in one go, and the read-back.
- Research: the six pages (`contract/fixtures/care/listResearch.json`). The papers are real, the words are ours and nobody has checked them. Above
  all the lines under "Ask first", the grade copied for each answer, and which illnesses on a Medical ID a page fits. Who signs a page, and how many
  a week: [`daily-read.md`](../docs/findings/daily-read.md).
- Every text under safety notices, help and topics is marked "Sample".

## Pharmacist

- The switch rule: same strength, form, way to take, device and pack, plus an approval record. Also the words for biosimilars.
- At the counter: clashes between medicines (no list yet, the page says so), swaps, part of a strip, batches that end before the course does.
- That a pharmacist checks each order and switch before it leaves, and that the doctor is told.

## Lawyer

- The code of the clinic in the patient app: whether name and year of birth of the account are enough proof, and how long a code works.
- A corrected prescription is a new version and the old one stays. Letters (`letter_paper.dart`): every sentence, what each has to say, and that none is dated back.
- The bill of the counter (`bill_view.dart`): seller, licence, number, batch and expiry, as rule 65(4)(3) of the
  [Drugs Rules, 1945](https://future.indiankanoon.org/doc/147665881/) asks, read on 1 Jan 2027. Whether it is complete, the lines on tax (with an
  accountant), a bill by phone message only, and how long it is kept.
- Medicines of Schedule H1 that go to a ward: today they stand in the same register under the name of the patient (rule 65(3)(h)). Whether the
  signed order of the ward is enough (rule 65(9)(b)) and what the register says then.
- A family member who signs for an admission, and a police case (MLC): what has to be written down, who is told, who may see it.
- Returns at the counter (sealed, no fridge, last 7 days, never back on the shelf), sales without a prescription, and which medicines stand in
  the group of the controlled ones.
- Admission: what may come later in an emergency, police cases, the wording of the consent. An order by phone, on a ward and at a home: who signs it
  later and by when.
- Before an operation: which words the talk with the patient needs, and that the patient has signed.
- Small lines taken off the staff screens, if one of them has to be there: "Every search is written down", "Audio is deleted once you sign" after a yes
  at check-in (it stays where the doctor asks), "A signed prescription never changes", "Kept for 3 years" on the register.
- Small lines taken off the patient screens, if one of them has to be there:
  - ABHA: "Your identity is not checked" when it is made with a mobile number only, "At 18 the ABHA becomes theirs", which papers a child needs and
    that a certificate has to name the parent, "Today's prescription and lab reports will link to your ABHA" at check-in, "No reports or
    prescriptions" and "it is logged" under emergency access (what can be read is shown, and "You are always told" stays).
  - Data rights: "Free. It never affects your care", also under a complaint. "Readings and doses stay on this phone, unless you share them" in
    the list of what we hold (the page This phone still says it). "Not a certificate" on each rule (the page of all rules still says it).
  - SOS: "Tell them you chose them" for an emergency contact, who is not asked. The notes "This demo sends nothing" and "made-up samples": the page
    still says that nothing is confirmed and to call 112, and past requests stand under "Samples".
  - Sign-up: what the phone number is for ("To reach you, and for SOS"), and "Read it once more. No code is sent to it".
  - Pharmacy: that a registered pharmacist checks the prescription before dispatch (the cart still shows "Pharmacist checks").
  - Payment: that the refund rule is one of the Reserve Bank for UPI and cards (the days and the amount stay).
- Less than 11 hours between two shifts: such a person is not offered for a shift. What each state asks for.
- Rates on display, the share of a visiting doctor, and which licences a hospital must show.
- Consents: sign-up (three ticks), records share, meal plan share (15 minutes; since January 2027 it holds the allergies, and only the medicines a diet depends on), doctor's page share, AI access, clinic check-in, listening in a visit, ABHA.
- Under 18: today the app stops and points to a parent. The DPDP Act asks for a parent's checked consent.
- SOS: "no help is confirmed", what contacts receive, sharing the location, and the button "Ambulance", which calls 108 and is not the same in every state. 102 (patient
  transport) is no longer named. An SOS that did not
  leave the phone goes out by itself when the internet is back. 112 also takes text messages ([112.gov.in](https://112.gov.in/about)), but
  how a person sends one is not described there, so the app does not offer it.
- Family: the sentence of the consent ("Raj will see today's medicines, until 11 Dec 2026"), that it ends after at most a year, and that the
  carer's own use counts as personal under the DPDP Act, section 3(c)(i). Whoever accepts reads that their name, email and looks are seen. The
  line "You cannot book, order or pay for them" was taken off that page.
- Nobody can act for a person who cannot consent (a child, or an adult with a lawful guardian, DPDP Act sections 2(j) and 9). A carer cannot
  book, order or pay in the other's name either.
- A payment the bank took and the shop did not see: the app says what the RBI rule of 2019 promises, five days and then ₹100 a day
  ([RBI](https://www.rbi.org.in/scripts/NotificationUser.aspx?Id=11693)). Whether it holds for each way to pay here.
- A record sent in a chat cannot be taken back, and stays open to the doctor.
- What a signed prescription must hold, and whether signing in the app counts.
- Proof on the visit link: year of birth, three tries, a day's pause.
- Pharmacy claims, the MRP line, how long a pharmacy keeps a prescription. How long recordings are kept.
- Registers that write themselves: Schedule H1, Form F of the scan room, medical waste. Whether an electronic one is enough in each state.
- Who has to keep the log of a clinic, and for how long. Whether two people at head office are enough for a new rule.
- EMD's own people see one record for 30 minutes with a reason and the owner's yes. Whether that is enough, and what the patient is told.
- What the front desk may keep of an ABHA card, what the waiting room screen may show (token numbers only today), and who may see money and records in which role.
- Visits at home: that a nurse on their own acts only on a doctor's order, which registration has to be checked and shown
  ([Nursing and Midwifery Commission Act, 2023](https://prsindia.org/billtrack/the-national-nursing-and-midwifery-commission-bill-2023); what of it is in force was not checked), what a request may
  say before the yes (age, sex, area, reason; no name or address), and who is told where a nurse is when "Not safe" is pressed.
- Records of two workplaces of one doctor stay apart. Head office sees numbers of a branch, never a patient.
- Grievance Officer: 15 days, the bodies to complain to, the ABDM helpline 14477.
- The body in 3D: the words of the credit line and where it stands (CC BY 4.0), and whether a body map that shows lab values counts as a
  medical device.
- Reads picked by the illnesses on the Medical ID: whether the yes on the phone is enough when nothing leaves it, and whether a proof of it has to
  be kept. Whether a page such as "Can type 2 diabetes go away?" can count as an advert under the Drugs and Magic Remedies Act, 1954.
- Alerts about a trend (`EMD_ALERTS`), as they may count as medical software.

## Hindi reader

- Nobody has checked the Hindi yet. `HINDI.md` holds the word chosen for each thing and says how to make the sheet for a reader and take the
  corrections back. First the terms, then SOS, consents, medicines, readings and payments.
- Words where people may say something else than the draft: बीपी for रक्तचाप, इमरजेंसी for आपातकालीन, अपॉइंटमेंट for मुलाकात.
- The doctor search finds English words only.
- The six pages under Research are in English only. Who turns them into Hindi, and who checks that?

## Owner

- The roles and what each may open: `docs/personas.md`, `apps/provider/lib/app/roles.dart`. Prices of the plans in the owner's app are samples.
- The names of the four staff apps, and that lab work is in the nurse's app and pharmacy in the reception's. Moving a job is one line in
  `staff_app.dart`.
- The limit of 25,000 rupees for an order without a yes is a sample: each hospital sets its own. The manager or the owner can say it.
- Should a large sum need the yes of a second person? Today one is enough.
- Name and contact of the Grievance Officer. Name of the support chat.
- Sign-in without SMS is decided ([decision 27](https://github.com/infroid/emd/blob/main/docs/decisions.md)) and in all five apps. Patients have
  no passkey yet: it comes with the real sign-in. A changed phone number or email is saved without a check.
- A phone number in an account is not proven any more. So whoever sends an invitation to look after them confirms who accepted, by name and
  email, before anything is shown. Is that enough for health data, or should the number be proven too
  ([decision 29](https://github.com/infroid/emd/blob/main/docs/decisions.md))?
- May a person write to any verified doctor without a paid visit?
- Refund when a visit is cancelled less than two hours before.
- An order can be cancelled for free until it leaves the pharmacy. Medicines that were handed over do not come back. Is that the wish?
- A refund, and a discount above 10%, wait for the owner's yes. An export of all data can be opened for 7 days.
- A share covers a kind of record between two dates. Should single records be possible?
- While its page is open, an SOS goes out by itself when the connection returns. Is that right after an hour too? Should an SOS work after the
  session ended?
- Whoever looks after somebody needs the app. Should a relative without the app get a page in the browser?
- May a person edit a medicine that no doctor of the app prescribed?
- The amount and way to take must be filled in for a new medicine. Without them no dose can be ticked.
- A guest cannot make an ABHA. Medicine times do not go to the phone's calendar.
