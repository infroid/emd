# help

"What do you need help with?" Each topic is a row that says how many answers wait behind it. Whoever finds none goes on to the chat, a call back or the Grievance Officer.

- Data: `helpTopicsProvider` in the language of the app, `supportMessagesProvider`, `grievanceOfficerProvider`.
- 112 is not on the Help page itself (Aman, 29 December 2026). It is under "How SOS works", in the results of a search that only finds SOS, and in the chat. Nobody watches the chat for emergencies.
- The ABDM helpline is with the answers about ABHA.
- Other screens open the chat with `context.open('supportChat', {'topic': 'recordAccess', 'about': id})`. The topic is a `SupportTopic`, and it goes to the team with the first message only.
- `supportDraft` holds the file that waits. What could not be sent stays in the field, and an uploaded file is not uploaded twice.
- An answer that no person wrote is marked as automatic.
