# day

Who is next, and which reply needs the doctor first? The queue of the day, and the follow-ups.

- Data: `clinicDayProvider`, `followUpsProvider`. Both load again every minute.
- A reply stays in the list until the doctor marks it as done. A possible red flag can only be closed after a call. For a clinician to confirm.
- "Why it is here" is put together from the symptoms and the medicines of the reply, in `widgets/reply_words.dart`. Only facts, no advice.
- The chat with a patient is `waFollow` with the id of the reply. How many replies wait shows in the bottom bar: `shared/open_replies.dart`.
