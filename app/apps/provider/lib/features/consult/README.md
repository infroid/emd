# consult

One visit: the app listens and writes down, the doctor reads every line and signs. Also the page that a patient shares.

- Data: `clinicVisitProvider`, `sharedPatientPageProvider`. The draft lives on the server, and every change goes through `changeDraft`.
- `listening.dart` sends each stretch of the recording when it ends. A stretch that cannot be sent stays in memory until it can. There is only a pretend `Recorder` (`recorder.dart`).
- `whatStops` says what stops the signature: an incomplete line, a changed dose without a yes, an allergy by name, allergies nobody asked about. For a clinician to confirm.
- Only `widgets/sign_sheet.dart` signs, once, for the version of the draft on the sheet.
- Every look at the shared page is written into the patient's log, so it is never loaded ahead.
