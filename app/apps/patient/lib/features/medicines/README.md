# medicines

Is anything running out, and when is it due? The list, one medicine, adding one in five short pages, and the consent for the meal plan partner.

- Data: `medicinesProvider`, `genericOffersProvider`, `prescriptionPapersProvider`, `dietSharePreviewProvider`. Count, alert, doses and reminders are only on the phone: `medicines_controller.dart` changes them after the server said yes.
- A dose is only logged through `shared/dose_sheet.dart`, and only when amount and route are known. `rxNew` asks for both and never fills them in. With `id` it changes a medicine.
- What a form can be measured in and taken by stands in `medicine_forms.dart`, the check of names against allergies in `medicine_draft.dart`. A clinician has to confirm both.
- `dietSheet` shares exactly the list that was shown. When the list changed meanwhile, it asks again.
