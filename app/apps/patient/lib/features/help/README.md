# help

Answers to common questions, and the ways to reach somebody: the chat, a call back, the ABDM helpline, the Grievance Officer.

- Data: `helpTopicsProvider` in the language of the app, `supportMessagesProvider`, `grievanceOfficerProvider`.
- 112 is on both pages. Nobody watches the chat for emergencies.
- Other screens open the chat with `context.open('supportChat', {'topic': 'recordAccess', 'about': id})`. The topic is a `SupportTopic`, and it goes to the team with the first message only.
- `supportDraft` holds the file that waits. What could not be sent stays in the field, and an uploaded file is not uploaded twice.
- An answer that no person wrote is marked as automatic.
