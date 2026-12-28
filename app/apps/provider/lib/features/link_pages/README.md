# link_pages

The pages a patient opens from a link of the clinic, without an account, and a chat to try out.

- Data: `myVisitProvider`, `myVisitSharingProvider`, `sampleChatProvider`, `bookingPageProvider`, `visitCodeProvider`. Every patient page is a `PatientPage`: English or Hindi, whatever the clinic app speaks.
- `pxBook` is the booking page of the website, `pxCode` the page behind the code that a patient scans at the desk (year of birth, once, 24 hours). The real ones will be plain web pages: these show the design.
- `pxChat` without an id is a sample, and nothing in it is sent. `pxChat` with the id of a reply is the real chat, from the side of the clinic.
- `check_in.dart`: nothing is chosen beforehand, and it is "sent" only when the server has it. The way to 112 is on every step.
- `visit_reminders.dart`: one reminder for each dose, on this phone only, off until the patient switches it on.
- A patient who came through a link never gets into the clinic app with Back: `backToVisit`.
