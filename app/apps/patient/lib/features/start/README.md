# start

The first page, signing in, and the three steps of a new account: number, consent, code.

- Ways in: ABHA (the page `abhaCreate`), Google, Apple, a link by email. Each opens `confirm` with `via`, and with the `proof` it already has.
- `signInProvider` signs in once. Who has an account goes home, anyone else fills in `signUpForm`. Only `PersonRepository` opens the session.
- Nothing is ticked beforehand. The number goes to the server with the consent, the version of the notice and the language it was read in.
- No code for a number that ABHA checked. Any other number is asked with `shared/code_sheet.dart`.
- Google and Apple have no plugin yet: `accountProof` makes up a proof for the pretend server and gives none to a real one.
