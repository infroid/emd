# research

What does science say today about what I have? One short read a day, all pages that fit, and safety notices about medicines.

- A page is ours: plain words, written from several published papers. Each point has the number of its paper, and each paper opens where it was published. Never copy an abstract.
- Data: `researchProvider` and `safetyNoticesProvider` are the same for everybody. `shared/research_fit.dart` and `research_words.dart` pick on the phone what fits, so the server never learns a condition.
- First a question: may the Medical ID pick the reads? Nothing is ticked beforehand. Before the answer nothing is picked. It can be changed under "Choose topics" and in Privacy.
- The read of today is the newest page that is new to the person. The first one opened stays for the day. Nothing new: "All read", and no row on Home or in the brief. No streaks, no counts.
- A page says how sure it is in the words of its source, never in ours. No grade in the source: "Not graded".
- **The pages in `listResearch.json` are drafts.** The papers are real, but no clinician has checked our words, and each page says so. A server for real patients never sends a page without `checkedBy`.
- Never an advice to change a medicine, no brand names: the only filled button asks a doctor. Adults only, because the studies are about adults. A child sees only the safety notices.
