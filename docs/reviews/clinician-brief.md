# Brief for a clinician: first EMD pilot

_Draft, 26 December 2026. No doctor has checked anything here yet. All numbers are our guesses, for you to correct. Every product choice is proposed, not final._

## In short

- EaseMyDisease (EMD) is planned software for clinics in India. The first version is for a doctor working alone, mainly in general medicine, diabetes and blood pressure care.
- The doctor dictates, EMD fills the prescription, and the doctor signs. On day 3 EMD asks the patient how they are, and shows worrying replies first.
- **Please answer questions 1 to 3 before the first real patient, and questions 4 to 7 before follow-up starts.** The rest can wait, see [Can wait](#can-wait).
- Best suited: a practising general physician who hears patients describe symptoms in Hindi and mixed Hindi-English. Questions 2 and 7 also need a second doctor.
- **(new)** marks a question that our plan had missed.

## What the pilot does

```mermaid
flowchart TB
  subgraph V["Visit day"]
    direction LR
    A["Patient books in the app<br/>or on the web page"] --> C["Doctor dictates,<br/>AI fills the draft<br/><b>Q2</b>"] --> D["Rules flag problems,<br/>doctor signs<br/><b>Q1</b>"] --> E["Patient opens the app<br/>or scans a QR code<br/><b>Q3</b>"]
  end
  subgraph F["After the visit"]
    direction LR
    G["Day 3: patient says<br/>better, same or worse<br/><b>Q5</b>"] --> H["Worrying replies<br/>go to the top<br/><b>Q4, Q7</b>"] --> I["Doctor calls, writes<br/>or offers a visit<br/><b>Q6</b>"]
  end
  V --> F
```

**Limits we have set on AI:**

- It writes only what the doctor said. It adds no medicine, dose, test or diagnosis.
- It never signs, and never sends advice to a patient.
- It translates and sorts replies. A doctor's word list runs first, and AI may raise the worry but never lower it.
- A patient who does not answer is shown as "no reply", never as "fine".

## Needed before the first real patient

### 1. Which problems should stop a doctor from signing?

**Plan today:** four checks lock the sign button until the doctor clears each one.

| Check | Lock, warn or drop? | Your change |
|---|---|---|
| Medicine matches a known allergy | | |
| Dose differs from the last prescription | | |
| Duration is missing | | |
| A word was not heard clearly | | |
| Same medicine twice. Our first spec asks for it, our newer doctor page leaves it out | | |

**Please also tell us:**

- Should an allergy match cover only that medicine, or its whole family?
- Clashes between two medicines are **not** checked in the pilot. Is that safe if the screen says so clearly? **(new)**
- Which Indian medicine list do you trust? We have not found a good one.

**Without your answer:** no real prescriptions in EMD.

### 2. How do we prove the voice draft is safe?

**Plan today:** 200 made-up dictations in Hindi, English and mixed speech, each marked by two doctors. The cases are made up because no real patient data is allowed before the legal review. To pass, medicine and dose must be right in 98% after the doctor's edits, and no line may appear that the doctor did not say.

- Are 200 cases and 98% enough?
- Which mistakes must never happen, even once?
- "After the doctor's edits" tests the doctor as much as the software. Should the draft also have a pass mark before edits? What should it be? **(new)**

**Without your answer:** the doctor types, no voice.

### 3. Which visits are private by default?

**Plan today:** abortion care, HIV, mental health and abuse notes are hidden from the front desk, bills, messages and family view.

- What is missing from this list?
- Should the doctor be able to mark any visit private?

**Without your answer:** we start with the list above.

## Needed before follow-up starts

### 4. Which words are red flags?

**Plan today:** the five samples below. Nobody has checked them. A match alerts the doctor within 1 minute and shows the patient one fixed line: call 112.

| What the patient means | Words they use, Hindi and mixed | Always urgent? | Not urgent when |
|---|---|---|---|
| Chest pain | | | |
| Breathlessness | | | |
| Fainting | | | |
| A fall | | | |
| Heavy bleeding | | | |
| _Add rows_ | | | |

- Which are missing for patients with diabetes or blood pressure problems?
- "No chest pain" must not raise an alarm. Which other phrases could mislead us?
- Who signs the list for each language, and how often is it reviewed?

**Without your answer:** no sorting. Replies are listed by time.

### 5. When do we ask, and what do we ask?

**Plan today:** day 3 for everyone, "better, same or worse", then a list of symptoms. The doctor can change the day or switch it off. The rows are our examples, please change them.

| Patient | Best day | Best question | Do not send when |
|---|---|---|---|
| Fever or infection | | | |
| Diabetes | | | |
| High blood pressure | | | |
| New medicine started | | | |
| Long-term patient, no change | | | |

**Without your answer:** the doctor picks the day for each patient.

### 6. What happens after a worrying reply?

**Plan today:** alert on the doctor's phone within 1 minute, it rings again at 2 minutes if not opened, the clinic's second contact at 5 minutes. There is no SMS behind it. Is that acceptable? The patient sees only "sent to your doctor" and "for an emergency, call 112".

- Are these times right?
- Who answers at night, on Sundays, or when the doctor is busy? Our plan does not say. Should messages go out only when the doctor can read the replies? **(new)**
- Could "sent to your doctor" make a sick patient wait? What should it say?
- If there is no answer, we remind once after 24 hours and then show "no reply". Is that enough?

**Without your answer:** follow-up stays off.

### 7. How good must the sorting be?

**Plan today:** at least 95% of red flags caught in each language, tested on 600 made-up replies of which 300 are red flags. The doctor still sees every reply, sorted or not.

- Is 95% acceptable? It means up to 5 in every 100 red flags are not moved to the top.
- Should the "always urgent" words in question 4 be caught 100% of the time? **(new)**
- How many false alarms a day would make you stop reading them? **(new)**

**Without your answer:** no sorting. Replies are listed by time.

## Can wait

Phase 2 is bigger clinics, Phase 3 is hospitals, Phase 4 is hospital chains.

| Topic | What we do until then | Needed by |
|---|---|---|
| Reasons to move a waiting patient up: unwell, very old, pregnant, small baby | Staff decide and pick a reason | After the first weeks |
| Critical lab values, and how big a change matters | No lab module | Phase 2 |
| Is 24 hours the right wait before a patient sees a report no doctor has read? | No lab module | Phase 2 |
| Vaccination schedule and recall rules | Not built | Phase 2 |
| Brand to generic swaps | Not built | Phase 2 |
| Emergency card: which facts to show | Not built | Phase 2 |
| Diet limits passed to MyFoodCraving (needs a dietitian) | Not built | Phase 2 |
| Health posts on clinic websites: who signs them | No posts | Phase 2 |
| Early-warning lines for adults, children and pregnancy | Not built | Phase 3 |
| Order sets, ward and theatre checks, discharge drafts | Not built | Phase 3 |
| Wording of emergency alerts | Only a plain 112 button | Phase 4 |

**No review needed:** health scores for organs and automatic advice lines appear in old designs. We propose to drop both.

## What we need from you

1. The tables above, filled in or marked up.
2. A signed and dated red-flag list for each language, with a review date.
3. Your view on who the second doctor could be.
4. Your fee and time, for questions 1 to 3 and questions 4 to 7 separately.

**Please do not send real patient details.** Made-up examples are enough.

_More detail, which we can send: first pilot spec, doctor workspace, AI rules and tests._
