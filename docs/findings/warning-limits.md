# Limits for dangerous readings

What the patient app does when a typed reading is dangerous, and where each number comes from. In the code: `app/packages/emd_core/lib/src/measures/limits.dart`, the words in `apps/patient/lib/shared/words_en.arb` (`danger…`).

**State: waiting for a clinician.** On 1 January 2027 Aman asked for the established Indian limits until a clinician is found. They are published numbers, no clinician has checked how the app uses them. For grown-ups only.

Pages were opened on 1 January 2027 through a reading tool that gives back short quotes. Before real patients use the app, somebody reads each source itself.

## The numbers

| Reading | Low | High | Source |
| --- | --- | --- | --- |
| Sugar, mg/dL | below 70 | | National Health Mission, [module for staff nurses on NCDs](https://aam.mohfw.gov.in/download/document/829bf86e304132dfae9962855c57dcd8.pdf), page 12, "15/15 rule". Also [ICMR workflow, type 1 diabetes](https://icmr.gov.in/icmrobject/uploads/STWs/1726567249_diabetes_mellitus_type_1.pdf) |
| Sugar, mg/dL | | above 250 | [ICMR workflow, type 1 diabetes](https://icmr.gov.in/icmrobject/uploads/STWs/1726567249_diabetes_mellitus_type_1.pdf): check ketones above 250 |
| Blood pressure, mmHg | | 180 or 120 and more | [ICMR workflow, hypertension in adults](https://www.icmr.gov.in/icmrobject/uploads/STWs/1778941063_hypertensioninadults_final.pdf), May 2026: emergency care with signs of organ damage, treatment without |
| Blood pressure, mmHg | upper below 90 | | [AIIMS Triage Protocol](https://pmc.ncbi.nlm.nih.gov/articles/PMC9639733/), red |
| Oxygen, % | below 94: see a doctor today | | Ministry of Health, [home isolation](https://pib.gov.in/PressReleasePage.aspx?PRID=1714991), April 2021: immediate medical attention |
| Oxygen, % | below 90: call 112 now | | [AIIMS Triage Protocol](https://pmc.ncbi.nlm.nih.gov/articles/PMC9639733/), red. Ministry of Health, [treatment of COVID-19](https://PRSINDIA.org/files/covid19/notifications/COVID_Clinical_Management_14012022.pdf), January 2022: severe |
| Heart rate at rest, a minute | below 50 | above 120 | [AIIMS Triage Protocol](https://pmc.ncbi.nlm.nih.gov/articles/PMC9639733/), red, "without fever" |
| Breaths a minute | below 10 | above 22 | [AIIMS Triage Protocol](https://pmc.ncbi.nlm.nih.gov/articles/PMC9639733/), red |
| Temperature, °C | | above 39 | [AIIMS Triage Protocol](https://pmc.ncbi.nlm.nih.gov/articles/PMC9639733/), red together with other signs |
| Temperature, °C | below 35 | | **Not from India.** [CDC](https://www.cdc.gov/winter-weather/prevention/index.html), below 95 °F. The Indian advice on cold waves calls it an emergency and gives no number |

## Where India has no number

- High sugar in type 2 diabetes: the [ICMR workflow](https://icmr.gov.in/icmrobject/uploads/STWs/1726567245_diabetes_mellitus_type_2.pdf) gives targets and no number for danger. The app uses the 250 of type 1 for everybody.
- "Very low" sugar (below 54): found only in papers from elsewhere. The app has one step for low sugar, because what to do first is the same.
- Peak flow, weight, steps, sleep, heart rate variability and lab values: no limit for use at home found. The app says nothing about danger there, only whether the doctor's target is met.

## What the page says

| Reading | Now | Signs for 112 | From |
| --- | --- | --- | --- |
| Low sugar | One tablespoon of sugar, measure again in 15 minutes | Cannot swallow, confused, fainting | NHM module: 15 g, such as one tablespoon of sugar, wait 15 minutes, check again |
| High sugar | Ask a doctor today | Vomiting, belly pain, fast breathing, very sleepy | [ICMR workflow, diabetic ketoacidosis](https://www.icmr.gov.in/icmrobject/uploads/STWs/1726567244_diabetic_ketoacidosis.pdf) |
| High blood pressure | Sit for 5 minutes, measure again | Chest pain, short of breath, confused, weak, trouble seeing or speaking | ICMR workflow, hypertension |
| Low oxygen | Sit up, warm the finger, measure again | Chest pain, confused, hard to breathe | Ministry of Health, home isolation |
| All others | Sit or lie still, measure again, or ask a doctor today | as fits | ours |

## How it behaves

- The page opens after every dangerous reading, also the second one in a row. "Is this right?" comes before it only when the number is far from the last one, because then it may be a slip of the finger.
- A danger counts for 12 hours. After that the reading only counts against the doctor's target.
- A heart rate counted by a watch does not open it: a watch also counts while its owner runs.
- The switch `EMD_ALERTS` turns all of it off, until a lawyer has said that the app may warn.

## For a clinician

1. Is above 250 right for somebody with type 2, and after a meal?
2. AIIMS also has a lower number below 60 as red. The app leaves it out, because many older people on tablets have it every day. Right?
3. Below 94 for somebody with a long lung disease: their own doctor may aim lower. The app does not know this yet.
4. One tablespoon of sugar for everybody, or other words for somebody whose kidneys are failing?
5. "Drink water" with fever, for somebody whose doctor limits water.
6. Pregnancy, and children: the app has no limits for them.
