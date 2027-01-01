# Names and highest doses of medicines

What the Doctor app holds a medicine against before it is signed, and where each number comes from. In the code: `app/packages/emd_data/lib/src/mock/dose_check.dart` (limits), `medicine_names.dart` (names), `medicine_check.dart` (allergy families and brands).

**State: waiting for a clinician.** On 1 January 2027 Aman asked for well established limits used in India until a clinician is found. These are published numbers. No clinician has checked how the app uses them.

Pages were opened on 1 January 2027 through a reading tool that gives back short quotes. Before real patients are treated with the app, somebody reads each source itself.

## The most in a day

| Medicine | Adult | Child | Source |
| --- | --- | --- | --- |
| Paracetamol | 4 g | 60 mg for each kg | Adult: [National Formulary of India 2011](https://www.kem.edu/wp-content/uploads/2019/12/NFI_2011-1.pdf), page 9, "max. 4g" (2 g for somebody who drinks much alcohol). Child: [National Health Mission](https://nhm.gov.in/New_Updates_2018/NHM_Components/Immunization/Guildelines_for_immunization/Paracetamol_Guidelines.pdf), 10 to 15 mg for each kg, at most four doses in 24 hours. Both the same in the [Indian leaflet of Calpol](https://india-pharma.gsk.com/media/6355/calpol-tablets-oral-suspension-and-paediatric-drops.pdf), June 2025 |
| Ibuprofen | 2.4 g | 40 mg for each kg | National Formulary of India 2011, page 7 |
| Diclofenac | 150 mg | not checked | National Formulary of India 2011, page 5 |
| Aspirin | 4 g | not checked | National Formulary of India 2011, page 4. Not for children under 16: the app does not say that yet |
| Tramadol | 400 mg | not checked | National Formulary of India 2011, chapter 1 |
| Metformin | 2,500 mg | not checked | [ICMR Guidelines for Management of Type 2 Diabetes 2018](https://medbox.org/index.php/dl/5e148832db60a2044c2d5206), table 7.1, page 24. The [Health Ministry manual](https://extranet.who.int/ncdccs/Data/IND_D1_NPCDCS_Medical_Officer%20Manual.pdf), page 19, stops at 2,000 mg |
| Glimepiride | 8 mg | not checked | ICMR 2018, table 7.1. [Delhi](https://health.delhi.gov.in/sites/default/files/Health/circulars-orders/ds.pdf) stops at 4 mg |
| Glibenclamide | 20 mg | not checked | Health Ministry manual, page 19 |
| Amlodipine | 10 mg | not checked | Health Ministry manual, table 5.2.2. [ICMR workflow, hypertension](https://www.icmr.gov.in/icmrobject/uploads/STWs/1778941063_hypertensioninadults_final.pdf), May 2026 |
| Telmisartan | 80 mg | not checked | ICMR workflow, hypertension, May 2026. [Indian leaflet of Telsite](https://sanofi.com/assets/countries/india/docs/science-and-innovation/for-healthcare-professionals/product-information/pharmaceuticals/telsite-pi-ccds-v2.pdf), February 2025 |
| Ramipril | 20 mg | not checked | Health Ministry manual, table 5.2.2 |
| Enalapril | 40 mg | not checked | Health Ministry manual, table 5.2.2 |
| Hydrochlorothiazide | 50 mg | not checked | Health Ministry manual, table 5.2.2 |
| Atenolol | 100 mg | not checked | Health Ministry manual, table 5.2.2 |

Where two Indian sources differ, the app takes the higher one: it is there to catch a slip, not to set the dose. Every other medicine says "dose not checked".

## How it counts

- All lines with the same ingredient are added up, also under a brand name: Dolo and Paracetamol are one medicine.
- A child is somebody under 18. Their limit goes by the weight that was measured at this visit, and is never more than that of an adult.
- Not checked, and said so: words instead of times ("when needed"), a brand with two medicines inside, no age, a child without a weight.
- More than the limit stops the signature. The doctor changes the dose, or writes why it is right. The reason stays with the prescription.

## On a ward

- The same check, with everything that runs at the bed. An order that is being changed is not counted twice.
- A medicine "when needed" counts once. The other times are counted when a nurse gives it ([`warning-limits-staff.md`](warning-limits-staff.md)).
- A dose over the limit cannot be taken by phone.
- "units" is written out, because "U" and "IU" are misread. This is our choice, for a clinician to confirm.

## Which names are known

From the [National List of Essential Medicines 2022](https://qps.nhsrcindia.org/sites/default/files/2022-09/nlem2022.pdf) of the Health Ministry, without vaccines. Added by us: a few medicines that are common in India and not on that list (such as rosuvastatin, sitagliptin, rabeprazole), blood products, and short names of drips (NS, RL, DNS). Seventeen brands are on a short sample list of our own.

- Every word of a name has to be known, apart from a strength, a form ("tablet", "SR") and a salt ("sodium").
- A name that is not known is never called free of a clash. The app says "name not known, not checked" and asks what is inside. The answer goes into the name: "Mox 500 (amoxicillin)". Then it is checked like any other, and the patient and the pharmacy can read it too.
- A licensed Indian list of brands is still to be bought. That is Aman's decision.

## For a clinician

1. Is each limit right for an app that only catches slips?
2. Under 18 as the line between child and adult. The National Formulary gives the adult dose of ibuprofen from 12 years.
3. Lower limits that the app does not know: weak kidneys (metformin), a weak liver or much alcohol (paracetamol), old age.
4. Diclofenac, tramadol and the medicines for blood pressure for a child: should they stop, and not only say "not checked"?
5. Limits for one single dose, for injections and for a whole course.
6. Which orders end when a stay ends. Today: all at once after a death, otherwise when the patient leaves the bed.
