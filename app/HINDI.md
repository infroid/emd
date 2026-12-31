# Hindi words

One word for each thing, in every text of the apps. **A draft: no native reader has checked it yet.** Read this before you write a Hindi text.

- Plain spoken Hindi, polite (`आप`), short. English words that people say anyway stay, in Devanagari.
- Numbers as 1, 2, 3. A sentence ends with `।`, a label and a button have no mark at the end.
- Words in `{ }` are filled in by the app. They stay as they are and may move.

To give the texts to a reader and take the corrections back:

```sh
uv run tool/hindi_review.py out patient hindi.xlsx     # writes the sheet
uv run tool/hindi_review.py back patient hindi.xlsx    # puts the corrections into the words files, then: dart run tool/words.dart
```

| English | Hindi | Not | Where it matters |
| --- | --- | --- | --- |
| Consent | सहमति | मंज़ूरी, रज़ामंदी | Every screen that asks for one |
| Share | साझा करें | शेयर | Consents, SOS, reports |
| Stop sharing | साझा करना बंद करें | | Consents, family |
| Privacy | गोपनीयता | निजता, प्राइवेसी | The privacy page |
| Medical ID | मेडिकल आईडी | चिकित्सा पहचान | What a helper sees in an emergency |
| Emergency | आपातकालीन | इमरजेंसी | SOS. People may say इमरजेंसी more often |
| Emergency contact | आपातकालीन संपर्क | | SOS |
| Location | लोकेशन | | SOS |
| Allergy | एलर्जी | प्रत्यूर्जता | Medical ID, medicines |
| Condition (illness) | बीमारी | | Medical ID, records |
| Medicine | दवा | औषधि | Everywhere |
| Dose | खुराक | डोज़ | Medicines, Home |
| Tablet | गोली | टैबलेट | Medicines |
| Missed (dose) | छूटी | मिस | Medicines, family |
| Prescription | पर्चा | पर्ची, प्रिस्क्रिप्शन | Medicines, pharmacy, visits |
| Sign (a prescription, a report) | हस्ताक्षर करें | साइन करें | Staff apps. साइन is only for साइन इन and साइन आउट |
| Reading | माप | रीडिंग | Blood pressure, sugar, weight |
| Blood pressure | रक्तचाप | बीपी | Readings. People may say बीपी more often. Staff lists with little room write BP |
| Vitals | वाइटल | | Staff apps: blood pressure, pulse, temperature taken together |
| Sugar | शुगर | शर्करा | Readings |
| Target | लक्ष्य | टारगेट | Readings |
| Reminder | रिमाइंडर | अनुस्मारक | Medicines, readings |
| Visit (with a doctor) | मुलाकात | विज़िट, अपॉइंटमेंट | Booking |
| Visit at home | घर पर मुलाकात | होम विज़िट | Staff apps |
| Request (for a visit) | अनुरोध | रिक्वेस्ट | Staff apps |
| Order (of a doctor) | डॉक्टर का आदेश | ऑर्डर | What a nurse may do at a home. Goods and lab tests keep ऑर्डर |
| Dressing (of a wound) | पट्टी | ड्रेसिंग | Staff apps |
| Record | रिकॉर्ड | अभिलेख | Records |
| Report | रिपोर्ट | | Records, lab |
| Test in a lab | जाँच | टेस्ट | Lab. टेस्ट is only for the SOS trial |
| Save | सेव करें | सहेजें | Every form |
| Delete | हटाएँ | डिलीट करें | Records, account |
| Free of charge | मुफ़्त | निःशुल्क | ABHA, visits |
| Bill | बिल | चालान | Pharmacy, insurance |
| Refund | रिफ़ंड | धनवापसी | Payments |
| Claim | क्लेम | दावा | Insurance |
| Pharmacy | फ़ार्मेसी | | On a list or a map also दवा की दुकान |
| Nominee | नॉमिनी | नामांकित व्यक्ति | Who may act for you |
| Research | शोध | रिसर्च, अनुसंधान | Research |
| Read (a short article) | लेख | | Research, Home, brief |
| Paper (a published study) | शोध पत्र | | Research |
| Not checked | जाँचा नहीं गया | असत्यापित | Phone numbers, records you typed |
| Offline | ऑफ़लाइन | | The line on top without internet |
