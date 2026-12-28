# link_pages

The pages a patient opens from a link of the clinic, without an account, and two chats to try out.

- Data: `myVisitProvider`, `myVisitSharingProvider`, `sampleChatProvider`. Every patient page is a `PatientPage`: English or Hindi, whatever the clinic app speaks.
- `waBook` and `waFollow` without an id are samples, and nothing in them is sent. `waFollow` with the id of a reply is the real chat, from the side of the clinic.
- `check_in.dart`: nothing is chosen beforehand, and it is "sent" only when the server has it. The way to 112 is on every step.
- `visit_reminders.dart`: one reminder for each dose, on this phone only, off until the patient switches it on.
- A patient who came through a link never gets into the clinic app with Back: `backToVisit`.
