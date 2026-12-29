# family

The only place in the app for anybody but the user: who looks after them, whom they help (by looking after them, with shared records, or as nominee), and the ABHA of their children.

- Data: `carersProvider`, `caredPeopleProvider`, `caredDayProvider(id)`, `careInviteProvider(code)` and `familyRepository` for looking after
  somebody; `familyProvider`, `sharedRecordsProvider`, `emergencyAuthorisationProvider` for the rest, which is only read.
- Looking after is a consent: nothing is chosen beforehand, nothing is shown before the other one accepts and the person confirms who that was (`WhoAccepted`), as signing in proves no phone number, it ends by itself after at most a year, and both sides can stop it at any time.
- `CaredDayView` draws a day for the carer, and for the person who wants to see what the carer sees. It says what is not marked and how old the news is, and never that a dose was not taken.
- The day is made on the phone (`emd_data`, `care_day.dart`). Only the parts a carer may see leave it, and nothing leaves it without a carer.
- A carer can do nothing in the name of the other one. `shared/cared_person.dart` has the dial, and the SOS row that Home shows too.
- Two things that are never mixed: a share is seen by this person, an emergency consent only by the hospital.
- The page of shared records has no actions. Whose they are and until when stands in the head, and after that time nothing of them is shown.
- The server has no question of a hospital that a nominee could answer, so nobody can approve or refuse here yet.
