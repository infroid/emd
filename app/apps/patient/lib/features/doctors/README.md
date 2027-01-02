# doctors

When is my next visit, and who can help me? The next visit, finding a doctor, their page, the main doctor and the chat with one.

- Data: `doctorSearchProvider`, `doctorProvider`, `specialitiesProvider`, `personProvider` (main doctor), `doctorMessagesProvider`.
- Others open `docResults` with `q`, `speciality` and `kind`, `docProfile` with `id` and `kind`. `kind` is the name of a `VisitKind`, and it goes on to `booking`.
- A filter counts while it is chosen and changes the list only with its button. `doctors_controller.dart` holds the filters.
- A doctor who is not in the register can be read about, not booked, written to or made the main doctor.
- `chat_controller.dart` keeps what was written and not sent, also after leaving the chat. Every try uses the same key, so nothing arrives twice.
- A record goes out only after its sheet named the doctor and the end. The end can not be moved later.
- One doctor in a list is `shared/doctor_row.dart`.
