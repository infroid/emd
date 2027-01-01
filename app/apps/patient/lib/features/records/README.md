# records

Where is my paper, and what does it say? The records tab, groups, categories, one record or lab report, sharing, adding a paper, and the body map.

- Data: `recordOverviewProvider`, `recordsProvider`, `recordProvider`, `recordDraftProvider`, `shareDoctorsProvider`, `bodyPartsProvider`.
- Only records are here. The check-in and the clinic code are in `visits`, readings in `track`.
- A record with lab values is always the lab page. `RecordRow` in `shared/record_row.dart` opens the right one.
- A share covers whole kinds and days, never single records. `share_controller.dart` works out which, and the page says it in full.
- Adding a paper goes step by step: `UploadStep` in `upload_controller.dart`. What the person checked lives in `review_controller.dart` until it is saved.
- The body map is one page: `AnatomyScreen`. The body itself is `BodyStage` of `emd_body3d`. A part that is out stays on the page, no other page
  opens. `shared/body_places.dart` says which part of the body belongs to which part of the records.
- A value nobody checked is saved as a draft. Nothing here praises a result: no word is not the same as "all is well".
