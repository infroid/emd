# Warning limits in the staff apps

As of 1 January 2027. Aman's word of that day: no clinician is known yet, so the apps use the well-established limits in India. **Every line waits for a
clinician.** These numbers decide when a nurse is told to call a doctor, and how soon a medicine may be given again. They name no illness and are
no advice.

In the code: [`vital_limits.dart`](../../app/apps/provider/lib/shared/vital_limits.dart) and [`dose_limits.dart`](../../app/apps/provider/lib/shared/dose_limits.dart), tested in `test/vital_limits_test.dart` and `test/doses_test.dart`.

**Grown-ups, from 18 years:** the same numbers as in the patient app, so that a patient and a nurse are told the same. They stand with their sources in
`warning-limits.md` beside this file (it comes with the patient app's fixes). A usual range turns a field red on a ward (oxygen 94 to 100, pulse 60 to 100
and so on). Those are older samples and not changed here.

## Children, under 18 years

| Value | The app calls a doctor | What the source says | Source |
| --- | --- | --- | --- |
| Breaths a minute | under 1 year 50, 1 to 4 years 40, from 5 years over 20 | Fast: under 2 months 60, 2 to 11 months 50, 1 to 5 years 40, over 5 years more than 20 | [1], [2] |
| Oxygen | under 92% | Refer at once under 92% | [1] |
| Pulse | under 1 year over 180, from 1 year over 120 | "HR > 180 in < 12 month old child, HR > 120 in > 12 month old child" | [3] |
| Pulse | under 60 | **No Indian limit found.** Commonly taught in paediatric life support | none |
| Upper BP low | under 1 year 70, 1 to 9 years 70 + 2 × age, from 10 years 90 | Under 70 in the first year, then under 70 + 2 × age | [3] |
| BP high | 140 or 90 | Stage 2 from 95th percentile + 12 or 140/90, whichever is lower | [4] |
| Temperature | under 1 year 37.5 °C or more, older above 39 °C | 37.5 °C or more is a danger sign up to 2 months. Older: as for grown-ups | [5] |
| Temperature | under 35.5 °C | Under 35.5 °C | [5], [2] |
| Sugar | under 70, over 250 mg/dL | Under 70 is low. Over 250: test urine for ketones | [6] |

For a clinician to look at first:

- The app knows years only. A baby under one year gets the stricter limit of two ages, so a fever of 37.6 °C at eight months calls the doctor.
- A pulse over 120 is common in a small child who cries or has fever. The source says 120 from the first birthday, so this may ring often.
- Over 20 breaths from 5 years is the source's word for fast breathing. Many healthy children of 5 or 6 are just above it.
- A high BP in a child depends on age, sex and height. The app only catches the clearly high ones.

## Medicines given when needed

| Medicine | The app allows | What the source says | Source |
| --- | --- | --- | --- |
| Paracetamol, from 12 years | every 4 hours, 4 g in a day | 500 to 1000 mg every 4 to 6 hours, at least 4 hours apart, 4000 mg a day at most (650 mg tablets: 3900 mg) | [7] |
| Paracetamol, under 12 years | every 4 hours, 4 doses in a day | 10 to 15 mg/kg, at least 4 hours apart, at most 4 doses in 24 hours | [8] |
| Every other medicine | not again within 4 hours | **An assumption of ours**, until the doctor's order holds its own gap | none |

The app adds up what was given today, from midnight. The real server has to look back 24 hours.

## Sources

All read on 1 January 2027 through a reading tool that gives back short quotes. The ICMR sheets are laid out in boxes, so their text comes out of
order. Before real patients use the app, somebody reads each page itself.

1. National Health Systems Resource Centre, common respiratory infections in children in India: <https://qps.nhsrcindia.org/sites/default/files/2021-05/Management%20of%20common%20Respiratory%20Infections%20in%20Children%20in%20India.pdf>
2. ICMR, Standard Treatment Workflows, Paediatrics, severe pneumonia, malnutrition: <https://www.icmr.gov.in/icmrobject/uploads/STWs/1725952336_paediatrics_all.pdf>
3. ICMR, Standard Treatment Workflow, sepsis and septic shock in children: <https://icmr.gov.in/icmrobject/uploads/STWs/1725952338_paediatrics_sepsis_and_septic_shock_in_children.pdf>
4. Indian Journal of Nephrology, high blood pressure in children in an outpatient setting: <https://indianjnephrol.org/approach-to-diagnosis-and-management-of-pediatric-hypertension-in-an-outpatient-setting/>
5. Integrated Management of Neonatal and Childhood Illness for India, as given by GMCH Chandigarh: <https://www.gmch.gov.in/sites/default/files/documents/IMNCI.pdf>. The F-IMNCI booklet of 2023 on nhm.gov.in could not be opened.
6. ICMR, Standard Treatment Workflows, Endocrinology, type 1 diabetes: <https://icmr.gov.in/icmrobject/uploads/STWs/1733214641_endocrinology.pdf>
7. Label of Calpol in India, 11 June 2025: <https://india-pharma.gsk.com/media/6355/calpol-tablets-oral-suspension-and-paediatric-drops.pdf>
8. National Health Mission, guidelines on paracetamol syrup after vaccination: <https://nhm.gov.in/New_Updates_2018/NHM_Components/Immunization/Guildelines_for_immunization/Paracetamol_Guidelines.pdf>
