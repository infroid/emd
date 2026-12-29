# start

The first page, signing in, and the two steps of a new account: number and consent.

- Ways in: ABHA (the page `abhaCreate`), Google, Apple, a code by email. Never an SMS ([decision 27](https://github.com/infroid/emd/blob/main/docs/decisions.md)). Each opens `confirm` with `via`, and with the `proof` it already has.
- `signInProvider` signs in once. Who has an account goes home, anyone else fills in `signUpForm`. Only `PersonRepository` opens the session.
- Nothing is ticked beforehand. The number goes to the server with the consent, the version of the notice and the language it was read in.
- Nothing proves the phone number: it is only a way to reach the person, so nothing may open because of it. ABHA checks its own (`phoneChecked`).
- Google and Apple have no plugin yet: `accountProof` makes up a proof for the pretend server and gives none to a real one.
