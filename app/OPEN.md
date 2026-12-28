# Still open

What a person has to decide or check before real patients use the apps. Clinical words and limits in the code are drafts, not advice. Take a line out when it is settled.

## Not real yet

- The server is pretend. Readings, doses, reminders, stock and an unsent SOS are kept in memory and are gone after a restart.
- The copies for when there is no internet are in memory too. The real ones have to be locked with the key of the phone, filled in the
  background, and wiped when the person signs out.
- No notification rings: medicine and measurement reminders, the morning brief, and red flags for the clinic.
- Played by the pretend phone (`emd_core`, `PhoneTools`): sign-in with Google, Apple or a passkey, camera, files, microphone, location, calls, health data, video.
- A clinic does not sign in yet, its id is fixed. The clinic's web pages are drawn in the app; the real ones are plain web pages.
- Faces stand in for photos. The application id `com.easemydisease.*` is a suggestion.

## Clinician

- Limits: above and below which a typed reading is refused, all sample targets, a goal that is too low, height and weight.
- What to say after a very high or very low reading. Now it is the same for all: "Ask your doctor what to do".
- The scores out of 100 for parts of the body. The server leaves `score` and `state` out until a clinician has approved how they are worked
  out, so the app shows the values of the lab only (`MockSwitches.scores` shows them in a test).
- Which lab results count as "needs a look", and which reading belongs to which body part.
- What counts as better or slipped in a week: three values in each week, a change of 1.5 percent.
- Medicines: the tables of forms, units and ways to take (`medicine_forms.dart`), the usual times 8 AM, 1 PM, 6 PM, 9 PM, whether the first day starts with the next dose, inhalers and injections counted by one for each dose.
- Reminders go off when a medicine is marked as finished, and stay on after a course that was not.
- Allergies are compared by name only, for the patient and for the doctor who signs.
- Check-in: the symptoms, the words around 112, and what makes and closes a red flag.
- What it means for care when a person hides allergies, conditions or medicines in an SOS.
- Which check-up is due when, which speciality does it, and the weekly tasks offered to everyone.
- Every text under Research, help and topics is marked "Sample".

## Pharmacist

- The switch rule: same strength, form, way to take, device and pack, plus an approval record. Also the words for biosimilars.
- That a pharmacist checks each order and switch before it leaves, and that the doctor is told.

## Lawyer

- Consents: sign-up (three ticks), records share, meal plan share (15 minutes), doctor's page share, AI access, clinic check-in, listening in a visit, ABHA.
- Under 18: today the app stops and points to a parent. The DPDP Act asks for a parent's checked consent.
- SOS: "no help is confirmed", what contacts receive, sharing the location, 108 and 102, which differ between states.
- A record sent in a chat cannot be taken back, and stays open to the doctor.
- What a signed prescription must hold, and whether signing in the app counts.
- Proof on the visit link: year of birth, three tries, a day's pause.
- Pharmacy claims, the MRP line, how long a pharmacy keeps a prescription. How long recordings are kept.
- Grievance Officer: 15 days, the bodies to complain to, the ABDM helpline 14477.
- Alerts about a trend (`EMD_ALERTS`), as they may count as medical software.

## Hindi reader

- All of `words_hi.arb`, first the consents, SOS and medicines. The doctor search finds English words only.

## Owner

- Name and contact of the Grievance Officer. Name of the support chat.
- Sign-in without SMS (Google, Apple, passkey, code by email) is only proposed. A changed phone number or email is saved without a check.
- May a person write to any verified doctor without a paid visit?
- Refund when a visit is cancelled less than two hours before.
- Orders cannot be cancelled or returned: the contract has no call for it.
- A share covers a kind of record between two dates. Should single records be possible?
- Should an SOS work after the session ended, and go out by itself when the connection returns?
- May a person edit a medicine that no doctor of the app prescribed?
- The amount and way to take must be filled in for a new medicine. Without them no dose can be ticked.
- A guest cannot make an ABHA. Medicine times do not go to the phone's calendar.
