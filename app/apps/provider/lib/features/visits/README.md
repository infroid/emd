# visits

Care at somebody's home: who is next, how to get there, what to do, and home again safely.

- Used by the home-visit doctor, the private nurse, the home-care nurse, and the front desk that hands visits out (`hvBoard`).
- Samples only, in `visits_controller.dart` and `area_controller.dart`: the contract has no visit at home yet. See `app/OPEN.md`.
- An injection or a drip opens only with a doctor's order. A visit ends only when every task is done or has a reason. For a clinician to confirm.
- Before "yes" a request shows no name and no address. For a lawyer to confirm.
- The patient sees the step ("on the way") and the time, never where the nurse or doctor is on the map.
- Vitals and used items are the pages of the ward, `nuVitals` and `nuUse`, opened with the name of the patient.
