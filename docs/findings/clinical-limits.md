# Limits at which a doctor is told at once

As of 1 January 2027. Aman's word of that day: no clinician is known yet, so the apps use the well-established limits in India. **Every line waits for a
clinician.** These numbers decide when a nurse is told to call a doctor. They name no illness and are no advice.

In the code: [`vital_limits.dart`](../../app/apps/provider/lib/shared/vital_limits.dart) and [`dose_limits.dart`](../../app/apps/provider/lib/shared/dose_limits.dart). The numbers are tested in `test/vital_limits_test.dart` and `test/doses_test.dart`.

## Grown-ups, from 18 years

| Value | The app calls a doctor | What the source says | Source |
| --- | --- | --- | --- |
| Oxygen | 92% or less | Refer at 92% or less (up to 50 years), under 90% (over 50) | [1] |
| Pulse | under 50, over 120 | Refer a breathless patient at under 50 or over 120 | [2] |
| Breaths a minute | 24 or more | 24 or more is moderate illness: to a ward. 30 or more is severe | [3], [1] |
| Breaths a minute | under 10 | **No Indian limit found.** NEWS2 calls urgently at 8 or less | [4] |
| Temperature | 39.5 °C or more | **No Indian limit found** between fever and heat stroke (40 °C) | [5] |
| Temperature | under 35 °C | **No Indian limit found.** NEWS2 calls urgently at 35.0 °C or less | [4] |
| Upper BP | under 90 | Under 90 with symptoms: refer at once | [2] |
| Upper or lower BP | 180 or more, 120 or more | 180 and/or 120: emergency care with symptoms, tablets without | [6] |
| Sugar | under 70 mg/dL | Under 70 is low sugar, with or without symptoms | [7] |
| Sugar | over 300 mg/dL | **No Indian limit found** for calling at once. Over 250: test urine for ketones (type 1) | [7] |

The usual ranges that turn a field red on a ward (oxygen 94 to 100, pulse 60 to 100 and so on) are older samples and are not changed here.

## Children, under 18 years

| Value | The app calls a doctor | What the source says | Source |
| --- | --- | --- | --- |
| Breaths a minute | under 1 year 50, 1 to 4 years 40, from 5 years over 20 | Fast: under 2 months 60, 2 to 11 months 50, 1 to 5 years 40, over 5 years more than 20 | [8], [9] |
| Oxygen | under 92% | Refer at once under 92% | [8] |
| Pulse | under 1 year over 180, from 1 year over 120 | "HR > 180 in < 12 month old child, HR > 120 in > 12 month old child" | [10] |
| Pulse | under 60 | **No Indian limit found.** Commonly taught in paediatric life support | none |
| Upper BP low | under 1 year 70, 1 to 9 years 70 + 2 × age, from 10 years 90 | Under 70 in the first year, then under 70 + 2 × age | [10] |
| BP high | 140 or 90 | Stage 2 from 95th percentile + 12 or 140/90, whichever is lower | [11] |
| Temperature | under 1 year 37.5 °C, older 39.5 °C | 37.5 °C or more is a danger sign up to 2 months. Older: as for grown-ups, **no limit found** | [12] |
| Temperature | under 35.5 °C | Under 35.5 °C | [12], [9] |
| Sugar | under 70, over 250 mg/dL | Under 70 is low. Over 250: test urine for ketones | [7] |

For a clinician to look at first:

- The app knows years only. A baby under one year gets the stricter limit of two ages, so a fever of 37.6 °C at eight months calls the doctor.
- A pulse over 120 is common in a small child who cries or has fever. The source says 120 from the first birthday, so this may ring often.
- Over 20 breaths from 5 years is the source's word for fast breathing. Many healthy children of 5 or 6 are just above it.
- A high BP in a child depends on age, sex and height. The app only catches the clearly high ones.

## Medicines given when needed

| Medicine | The app allows | What the source says | Source |
| --- | --- | --- | --- |
| Paracetamol, 12 years and older | every 4 hours, 4 g in a day | 500 to 1000 mg every 4 to 6 hours, at least 4 hours apart, 4000 mg a day at most (650 mg tablets: 3900 mg) | [13] |
| Every other medicine | not again within 4 hours | **An assumption of ours**, until the doctor's order holds its own gap | none |

Nobody under 12 years gets a daily amount from the app: it does not know the weight that the dose was worked out from.

## Sources

All read on 1 January 2027 from the text of the page. Two of the ICMR sheets are laid out in boxes, so their text comes out of order. A clinician has to look at the sheets themselves.

1. ICMR, Standard Treatment Workflows, Pulmonology, acute respiratory infection in adults: <https://icmr.gov.in/icmrobject/uploads/STWs/1725952328_pulmonology_all.pdf>
2. ICMR, Standard Treatment Workflows, Cardiology, "Heart failure: a breathless patient", atrial fibrillation, slow heartbeat: <https://www.icmr.gov.in/icmrobject/uploads/STWs/1768823344_cardiology-1.pdf>
3. Ministry of Health and Family Welfare, AIIMS and ICMR, adult COVID-19 guidance, 5 January 2023. It is for one illness: <https://covid19dashboard.mohfw.gov.in/pdf/ClinicalGuidanceforManagementofAdultCOVID19Patientsupdatedason05thjan2023.pdf>
4. Royal College of Physicians, London, NEWS2. Not Indian, used only where no Indian limit was found: <https://www.rcp.ac.uk/media/ctulqqbn/news2-executive-summary_0.pdf>
5. National Centre for Disease Control, training manual on heat illness for medical officers: <https://ncdc.mohfw.gov.in/wp-content/uploads/2024/05/3-Training-Manual-for-Medical-Officers-on-Prevention-and-Management-of-Heat-Related-Illnesses.pdf>
6. ICMR, Standard Treatment Workflow, hypertension in adults, May 2026: <https://www.icmr.gov.in/icmrobject/uploads/STWs/1778941063_hypertensioninadults_final.pdf>
7. ICMR, Standard Treatment Workflows, Endocrinology, type 1 diabetes: <https://icmr.gov.in/icmrobject/uploads/STWs/1733214641_endocrinology.pdf>
8. National Health Systems Resource Centre, common respiratory infections in children in India: <https://qps.nhsrcindia.org/sites/default/files/2021-05/Management%20of%20common%20Respiratory%20Infections%20in%20Children%20in%20India.pdf>
9. ICMR, Standard Treatment Workflows, Paediatrics, severe pneumonia, malnutrition: <https://www.icmr.gov.in/icmrobject/uploads/STWs/1725952336_paediatrics_all.pdf>
10. ICMR, Standard Treatment Workflow, sepsis and septic shock in children: <https://icmr.gov.in/icmrobject/uploads/STWs/1725952338_paediatrics_sepsis_and_septic_shock_in_children.pdf>
11. Indian Journal of Nephrology, high blood pressure in children in an outpatient setting: <https://indianjnephrol.org/approach-to-diagnosis-and-management-of-pediatric-hypertension-in-an-outpatient-setting/>
12. Integrated Management of Neonatal and Childhood Illness for India, as given by GMCH Chandigarh: <https://www.gmch.gov.in/sites/default/files/documents/IMNCI.pdf>. The F-IMNCI booklet of 2023 on nhm.gov.in could not be opened.
13. Label of Calpol in India, 11 June 2025: <https://india-pharma.gsk.com/media/6355/calpol-tablets-oral-suspension-and-paediatric-drops.pdf>
