# insurance

What is left of the cover, the card for a counter, and the claims.

- Data: `insurancePoliciesProvider`, `claimsProvider`, and `careRepository` for everything that is sent.
- Sums on the dial are rounded so that nobody counts on money that is not there. The spoken label has them exact.
- A claim whose insurer waits for a document stands first, and sending that document is the button of the page.
- `ClaimSender` keeps the key of a claim over every retry, so the insurer gets it once. A file that has arrived is not uploaded again.
- Each sheet says who gets what before the person presses Send. A policy that has ended takes no claim.
