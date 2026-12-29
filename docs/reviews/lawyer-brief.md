# Brief for a health-tech lawyer: first EMD pilot

_Draft, 26 December 2026. This is our own reading of the rules, not legal advice. Kindly correct it where it is wrong. Every product choice below is proposed, not final._

## In short

- EaseMyDisease (EMD) is planned software for clinics in India, with an app for their patients.
- The first pilot is 2 doctors in one-doctor clinics, free of charge. It grows to 5 doctors when follow-up messages are added.
- Only made-up data is used until this review is done.
- **Please answer questions 1 to 7 before the first real patient, and question 8 before follow-up starts.** The rest can wait, see [Can wait](#can-wait).
- **(new)** marks a question that our plan had missed.

## What the pilot does

```mermaid
flowchart TB
  subgraph V["Visit day"]
    direction LR
    A["Patient<br/>books in app<br/>or web page<br/><b>Q7</b>"] --> B["Patient<br/>gives<br/>consent<br/><b>Q2, Q4</b>"] --> C["Doctor<br/>dictates, AI<br/>fills the draft<br/><b>Q1, Q5</b>"] --> D["Rules flag<br/>problems,<br/>doctor signs<br/><b>Q1, Q6</b>"] --> E["Patient<br/>opens app or<br/>scans QR code<br/><b>Q7</b>"]
  end
  subgraph F["After the visit"]
    direction LR
    G["Day 3: patient says<br/>better, same or worse<br/><b>Q7</b>"] --> H["AI translates and puts<br/>worrying replies first<br/><b>Q1</b>"] --> I["Doctor calls, writes<br/>or offers a visit<br/><b>Q8</b>"]
  end
  V --> F
```

| Point | Plan |
|---|---|
| Data held | Name, phone, reason for visit, readings, the doctor's dictation and its text, prescription, replies, payments, consent and access logs |
| Where | Database and files in Mumbai. AI model on a route that stays in India |
| Outside firms | Cloud, push notices, email, speech-to-text, AI model, UPI payments. No vendor contract has been read yet |
| What AI does | Fills the draft from the doctor's words, translates replies, sorts replies. It never diagnoses, advises or sends |
| Who decides | The doctor signs every prescription and acts on every reply |
| Not in the pilot | Video consults, pharmacy, lab, insurance, the national health network (ABDM), hospitals |

## Needed before the first real patient

### 1. Is any part of this a medical device?

**Please give a written opinion, with the class if a licence is needed:**

1. AI sorts patient replies so that worrying ones come first. A doctor's word list runs first. The AI may raise the worry, never lower it.
2. The same sorting with the word list only, no AI.
3. Plain rules that lock the sign button: allergy match, dose change, missing duration, unclear word. **(new)**
4. AI that turns the doctor's dictation into prescription fields.

**Our reading:** the test is what the software does, not whether it uses AI. Records and billing fall outside. Software that only informs a decision is still class B when the condition is critical, so item 1 is close to the line, and item 2 may be too.

**If the answer is late:** replies are listed by time with no sorting, the doctor types instead of dictating, and allergies are shown without an automatic check.

### 2. Who answers for the data?

**Is EMD the clinic's processor for the clinic file, and a fiduciary for the patient app, when both show the same record?**

**Our reading:** yes, two roles, kept apart. Training AI on patient data or comparing clinics would change this, so both are off.

**If the answer is late:** no pilot. The contracts and the notice depend on it.

### 3. Contracts

**Please draft or review the clinic contract, and list the terms that every vendor must accept.** They should settle:

- Who tells patients about a breach, and how fast.
- Who is liable if a worrying reply is missed, or a wrong draft line is signed, and whether the pilot needs insurance. **(new)**
- What happens to the data when a clinic leaves. We propose a full export, then 90 days of read-only access.

**Our reading:** a processor needs a valid contract, and the clinic stays responsible for what we do. The 6-hour report to CERT-In applies today. The 72-hour report to the Data Protection Board starts in May 2027.

**If the answer is late:** no patient data enters EMD.

### 4. Consent and notice

**Please review the notice (English, Hindi, Marathi), privacy policy and terms.** Please also confirm:

- Is a tap in the app or on our web page enough proof of consent?
- May clinic staff record a spoken yes from a patient who cannot read?
- Is a separate yes needed for recording the consult when only the doctor's dictation is captured?

**Our reading:** care, follow-up messages, recording and AI help are four separate questions, each with its own off switch. The 2011 privacy rules (SPDI) bind until May 2027. We follow both sets, and the stricter one wins.

**If the answer is late:** a signed paper form at the desk can replace the tap. The wording still needs your review.

### 5. Deleting audio, and access after withdrawal

- **May we delete the consult audio as soon as the doctor signs?** The new rules ask for personal data to be kept at least one year. Does that bind EMD when it is only the processor?
- **After a patient withdraws consent, may the treating doctor still open their own old notes?**

**Our reading:** delete the audio and keep the text for one year. The doctor may open old notes with a stated legal reason.

**If the answer is late:** no recording, the doctor types. Notes are locked after withdrawal.

### 6. Signing a prescription

**Is a Google, Apple or email sign-in plus a passkey (fingerprint or face unlock) enough, or is a formal digital signature needed?** Will any pharmacy have to accept it, including for Schedule H1 medicines?

**Our reading:** not settled. Rule 65 asks for a written, signed and dated prescription. The text we read does not mention electronic signatures.

**If the answer is late:** the clinic prints it and the doctor signs by hand. The pilot can start this way.

### 7. The QR code and the notice

**After signing, the clinic shows a QR code. It works once, for 24 hours, and asks the year of birth. Is that enough before the page shows a prescription?** And is a phone notice with only the clinic's name already health data?

**Our reading:** enough for one visit, because the patient is in the room. The notice has no health words. Everything older needs sign-in.

**If the answer is late:** the clinic prints the prescription, and the page opens only after sign-in.

## Needed before follow-up starts

### 8. Is the doctor's follow-up a telemedicine consult? (new)

After the day 3 reply, the doctor may call, write advice or approve a repeat medicine from a distance. Our plan says telemedicine rules start only with video consults. We now doubt this.

**Do the 2020 Telemedicine Guidelines apply here?** If yes, what must be recorded, and which medicines may be repeated?

**Our reading:** probably yes. The guidelines cover follow-up with the same doctor for the same problem within 6 months. They ask for a recorded yes when the clinic starts the call, and for logs to be kept.

**If the answer is late:** the doctor may only offer a visit.

## Can wait

| Question | What we do until then | Needed by |
|---|---|---|
| Record standards of 2016 say never destroy a record. The privacy law says erase on request. Which wins for a private clinic? How long for outpatient, children's and court-case files? | Records are locked, nothing is erased | First erase request |
| What proof of parenthood is enough in the patient app? | Pilot takes adults only **(new)** | First child in the app |
| Is hiding abortion care visits from the desk, bills, messages and family view enough? We have not read that law's text | Hidden, with every view logged | First such visit |
| May real missed replies join our test set, with consent and names hidden? Does that count as research needing an ethics committee? **(new)** | Made-up cases only | First real test case |
| May a clinic page show the doctor's photo, rooms or awards? | None are shown | Clinic web page |
| May we say "designed for India's data protection law"? | We do not say it. The old HIPAA claim is being removed, as that is a US law | Next website change |
| May the text of notices be erased after 30 days? | Kept | After the pilot |
| How long must audit logs, consent proof and money records be kept? | Logs 3 years, bills 8 years, consent proof as long as the record plus 1 year | End of year one |
| Which state clinic laws apply? Maharashtra's Assembly passed a new bill on 16 December 2026 | Registration number is stored | Choice of pilot state |

**Later phases, for information only.** This list is shortened. Every item marked "lawyer" is on its module page in the plan.

- **Phase 2, bigger clinics:** ABDM consent next to privacy-law consent, pharmacy delivery and generic swaps, giving medicine without a drug licence, partner labs, recall messages and health camps, hand-over of diet details to MyFoodCraving.
- **Phase 3, hospitals:** inpatient file periods, early-warning colours and cited answers as a medical device, surgical consent on a tablet, pregnancy scan forms, waste and radiation papers, licences for medical text.
- **Phase 4, chains:** moving a file between two companies of one chain, franchises, liability for emergency alerts.
- **Free phone check:** a person proves their number by sending EMD one WhatsApp message with a code and no health words. EMD never answers. Meta then learns that the number uses a health app. Is that allowed, and what must the notice say?

## What we do not have yet

1. The registered company name and type, to be confirmed.
2. The state and city of the pilot.
3. Drafts of the clinic contract, notice, privacy policy and terms.
4. The final vendor list.
5. A named person for patient complaints, which the plan requires before the first real patient.

## What we need from you

1. A written opinion on question 1.
2. The clinic contract, and the must-have terms for vendors.
3. Corrections to the notice, privacy policy and terms.
4. Short answers to questions 2, 5, 6, 7 and 8.
5. Your fee and time for questions 1 to 8, quoted separately from the "Can wait" list.

## Rules we read

All opened on or before 25 December 2026. We can also send our full source list and rule map.

- [Data protection Act, 2023](https://www.indiacode.nic.in/bitstream/123456789/22037/2/a2023-22.pdf): sections 5 to 9 and 12
- [Data protection Rules, 2025](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf): rules 3, 6 to 10, 12 and 14
- [SPDI Rules 2011, status until May 2027](https://www.taxmann.com/post/blog/spdi-rules-vs-dpdp-act)
- [CERT-In directions, 2022](https://www.cert-in.org.in/PDF/CERT-In_Directions_70B_28.04.2022.pdf)
- [CDSCO guidance on medical device software](https://www.cdsco.gov.in/opencms/export/sites/CDSCO_WEB/Pdf-documents/Guidance-document-on-Medical-Device-Software-under-MDR-2017.pdf), and [a law firm note on its date and scope](https://www.nishithdesai.com/default.aspx?id=15623)
- [Telemedicine Practice Guidelines, 2020](https://covid19dashboard.mohfw.gov.in/pdf/Telemedicine.pdf)
- [Drugs Rules, rule 65](https://future.indiankanoon.org/doc/134442546/)
- [Health record standards, 2016](https://esanjeevani.mohfw.gov.in/assets/guidelines/ehr_guidlines.pdf)
