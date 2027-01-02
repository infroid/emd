# abha

Which records come from where, and who may ask for them? The ABHA of the person and of the children, consents, linked hospitals and labs, the scan at a counter, emergency access.

- Data: `abhaProvider` and the consents of emd_data. The words about consents are in `shared/consent_words.dart`, `consent_language.dart` and `consent_picture.dart`.
- A consent is read in English or Hindi and is never ticked beforehand. It can be ended at any time.
- `scan_controller.dart` only looks for the code of a counter. Nothing is shared before the person has seen what goes. Who has booked a visit
  there today keeps its number and lands on the page of the queue.
- For a lawyer and the ABDM to confirm: the words of the consents, the papers for a child, the helpline 14477.
