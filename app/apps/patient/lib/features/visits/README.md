# visits

When is my visit, and what did we agree? Booking, paying, changing, the video call, and the notes afterwards.

- Data: `visitsProvider`, `visitProvider`, `visitsRepository`. A visit is paid by an order (`visit-orders/:id`), so an answer that got lost never charges twice.
- Everything about a visit is here: the next one stands on top of Doctors, `appointments` ("Your visits") has the check-in and the clinic code.
  `VisitRow` (`shared/visit_words.dart`) offers the check-in on the day of the visit, then the queue (`Visit.checkedInAt`).
- `check_controller.dart` stands before every call: camera, microphone and recording are off until the person switches them on.
- `call_controller.dart` runs the call over a `CallLine`. The pretend line follows the switches of the pretend server; a real one needs a video service.
- A lost connection stops the recording and lets go of camera and microphone. Both come back with the call, the recording does not.
- For a clinician and a lawyer to confirm: the recording consent and how long a recording is kept, and the refund rules.
