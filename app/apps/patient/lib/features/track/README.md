# track

What needs a look, and what do I do about it? My health, a topic, one measure, what to track, the sources, to do, the week, one page for the doctor.

- Data: all of it stays on the phone (`readingsProvider`, `targetsProvider`, `trackPlanProvider`, `stepsProvider`, `dataSourcesProvider`), but for the doses (`medicinesProvider`) and a page that the person shares (`doctorViewsProvider`, `rightsRepository`).
- A value is written and drawn by `shared/measure_words.dart` and logged by `shared/log_measure.dart`, also in other features. Every value can be undone, corrected and removed. One far off the dial is asked for once more (`isFarOff`). Beyond a published limit (`dangerOf`, sources in `docs/findings/warning-limits.md`) `shared/danger_sheet.dart` opens every time: low or high, what to do now, when to call 112. It names no illness.
- `Your health` has what needs a look on top, in the order of `needLook` (emd_core), then the last values, then a key for each topic.
- A topic is as good as its worst measure. An old value says how old it is, and what was never measured says so.
- Rules in `*_controller.dart` compare with the person's own target only. What a clinician has to confirm says so in a comment.
- `doctor_controller.dart` makes the page, and exactly that page is sent.
