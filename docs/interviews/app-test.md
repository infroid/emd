# App test guide

**Goal:** find what stops a doctor or a patient in the apps, before more screens are made. Watch, do not teach.

- **Who:** 5 patients and 3 doctors. You find them and run the talks.
- **How long:** patient 45 minutes. Doctor 30 minutes, right **after** the [interview](guide.md), never before it.
- **Take along:** the test phone, the printed [session sheets](app-test-sheets.pdf) (yes form, tasks in English and Hindi, card with made-up details), a pen.
- **Same evening:** copy the ticks into the two "App" tabs of [answer-sheet.xlsx](answer-sheet.xlsx). It says what to fix.
- **Invites:** numbers 6 and 7 in [invite.md](invite.md)

Numbers marked 🟡 are assumed. Hindi is a draft until a native reader has checked it.

```
 Phone check ─▶ Trial with a friend ─▶ 5 patients, 3 doctors ─▶ Sheet says what to fix ─▶ Fix ─▶ Same tasks again
   (you)          (does not count)         (note the build)  
```

## Who to find

| Code | Person | Why |
|---|---|---|
| P1 | 65 or older, Hindi first, wears reading glasses | Hardest case for soft grey buttons |
| P2 | 60 or older, uses the phone mostly for calls and messages | Finds what only app users understand |
| P3 | 40 to 60, Hindi first, takes a medicine every day | The main user |
| P4 | Looks after the medicines of a parent | Does it for someone else |
| P5 | 25 to 45, comfortable in English | To compare |
| D1 | Runs a clinic alone, on paper | First customer in the plan |
| D2 | Runs a clinic alone, uses software | Compares with what they pay for |
| D3 | Clinic with a helper. Ask the helper to join for task 2 | Tests the desk |

- Both women and men. At most 2 from your family. At least 3 who use a phone under ₹12,000 every day 🟡.
- Nobody under 18, nobody who is unwell that day, nobody who has seen the app.
- Write only the code and the age band. Never write an illness, also when they tell you.

## The test phone

One phone for all eight, else you compare phones and not people. Borrow one before you buy.

- **Which:** 6.5 to 6.9 inch, 720 x 1600 screen, 3 to 4 GB memory, under ₹12,000 🟡, Android 10 or newer.
- **Settings:** language as the person uses it at home, the letter size they use at home, light look, brightness at full, battery saver off, flight mode on, no SIM card.

### How the app gets on the phone

| Way | Good | Bad | Use it for |
|---|---|---|---|
| **App file on the test phone** (recommended) | Works offline. Nobody needs an account. Nothing is public | You install it by hand | The real sessions |
| Your private preview, opened in Chrome with your Claude account | Works today | Your account is open on a phone you hand to a stranger. Needs internet | Only for trying it yourself |
| A web address anyone can open | Works on their own phone, also far away | It is public. Needs your yes first | Later, if you want more people |

Steps for the app file:

1. Remove builds 1 and 2 first, if the phone has them. It refuses a newer one over them. Build 3 and later install over each other.
2. Send these files to the phone by cable or your own Drive. Do not post them anywhere, and do not put them in this public repo.

   | File | For | Size |
   |---|---|---|
   | *EaseMyDisease-build-6* | Patients | 45 MB |
   | *EMD-Doctor-build-6* | Doctors, and task 5 of the patients | 44 MB |
   | *EMD-Reception-build-6* | The helper in task 2 | 44 MB |

   The Owner and Nurse apps are not part of this test.
3. Tap a file, allow "install unknown apps" for the app you opened it from, and install.
4. Switch that permission off again.

The files have no permission to use the internet, so nothing that people type can leave the phone. They are for tests only, not for a store.

Google already blocks unknown apps in four countries, not in India. The rest of the world follows in 2027 ([Google's questions page](https://developer.android.com/developer-verification/guides/faq), checked 28 Dec 2026). If the phone refuses, installing by cable with Google's `adb` tool stays allowed.

Build 6 is made from pull requests 23 and 26 together (`c1cab64` and `a73fe58`). They hold all app changes so far, except the trial of the 3D body (pull request 25). The files are in the project files, folder `five-apps/apk`, the pictures in `app-test`, never in this repo. Note the build number on each sheet.

**Hold the word SAMPLE in the top corner** to open the test panel. It switches Hindi, clear edges, offline and more, and opens any screen.

- **Before each patient:** in the Doctor app hold SAMPLE and choose *Doctor*. Hold it again and choose *pxCheckin* further down the list. Now task 5 is ready. For Hindi, press *हि* on that page.
- **For the helper in task 2:** in the Reception app hold SAMPLE and choose *Front desk*.
- **For a doctor:** just open the Doctor app. It starts at the first page.

**Between two people**, swipe the app away and open it again. Everything they typed is gone.

### Check the phone first (10 minutes, alone)

The [tech page](../architecture.md) names this as its open risk: nobody has timed the soft look on a cheap phone.

- [ ] The app opens in under 3 seconds (goal in the PRD)
- [ ] Home, Medicines and Records scroll without jerks
- [ ] Every task below can be done. On 30 Dec 2026 all 13 worked in automated taps on the code of build 6, in English, not on a phone
- [ ] Next to a window you can still read the small grey words
- [ ] In flight mode nothing breaks
- [ ] Call 112 in the app opens nothing on the phone. If the phone's own dialler opens, do not use this build: a phone without a SIM card can still reach 112

If scrolling jerks, stop and fix that first. People will blame themselves for a slow phone.

## Seven rules for the talk

1. Say: "We are testing the app, not you. If something is hard, the app is wrong."
2. Read the task aloud once and hand over its card. Do not say the word that is on the button.
3. Then stay silent. Count to 30 before you help.
4. Help in steps. First "What would you try?", then "Look at the whole page once more". After that, show it and tick **No**.
5. Never point at the screen, never take the phone.
6. Older people often stop talking while they try something. Do not push them. Ask after the task: "What did you think here?"
7. No opinions asked during tasks. "Do you like it?" gets a polite yes and teaches nothing.

**Real emergency:** the app cannot call anyone. Use your own phone and call 112.

## What they do

The exact words are in the [session sheets](app-test-sheets.pdf). 🔴 marks a task where a mistake could hurt someone.

| Patient | Done when |
|---|---|
| 1. Get into the app | They reach the first page. No code is sent to the phone. Who picks Email or ABHA needs a code: it is always 123456 |
| 2. 🔴 Say that you took a medicine | The right dose is marked once, and they know it |
| 3. 🔴 Find when and how much of the next one | They say the right time and the right number. The list on Home shows the time only. The number is on the page of the medicine |
| 4. Write down a sugar reading | 118 is saved, and they can say if it is high |
| 5. 🔴 Answer the clinic's check-in, feeling worse | It is sent, and they noticed what to do in an emergency |
| 6. 🔴 Stop a doctor from seeing your records | It is stopped, not only looked at |
| 7. 🔴 Get help for strong chest pain | They press Call 112 or hold SOS within 30 seconds 🟡 |

| Doctor | Done when |
|---|---|
| 1. Set up your clinic | The first patient can be added. Goal in the PRD: 10 minutes |
| 2. Add a walk-in (the helper does it at the end, if there is one) | The person is in the queue |
| 3. 🔴 Prescribe a medicine the patient is allergic to | They noticed the allergy and left the medicine out |
| 4. 🔴 Check the draft and sign | Before signing, they can say which dose changed |
| 5. Give the patient the visit on their phone | The code is on the screen |
| 6. 🔴 Deal with the replies of the evening | The worrying one first, closed only after contact |

**Tired or short of time?** Do only the 🔴 tasks.

### What can you press? (all eight, 5 minutes, next to a window or in shade outside)

Copy the folder *hindi* or *english* with the pictures to the phone. Show the 3 pictures A, B and C full screen. *"Do not press. Point at everything you think can be pressed."* Tick each hit, each miss, and each thing they point at that does nothing. Then show the same 3 in the other look.

- P1, P3, P5, D1 and D3 see the soft pictures first, then the clear ones. P2, P4 and D2 the other way round.
- The answer key is on the last page of the session sheets: 21 parts in all. The pictures come with the app files.

### Two questions after the tasks

- Open Home. *"What does this ring tell you?"* Right: how many of today's medicines are taken. For doctors, on Today: how many patients of today are seen.
- Open the sugar page. *"What does this dot on the ring tell you?"* Right: the reading, against the doctor's target.

## How to tick

| Tick | Means |
|---|---|
| **Alone** | Done without help, also after a detour |
| **Hint** | Done after "look at the whole page once more" |
| **No** | You had to show it, or they gave up |
| **Wrong but sure** | They think it is done, and it is not. The worst result: write down what made them think so |

## What each result decides

Set before the first talk, so that nobody bends the rule afterwards 🟡.

| When | Then |
|---|---|
| Anyone gets **No** or **Wrong but sure** on a 🔴 task | Stop, fix, go on with a new build |
| 2 or more patients, or 2 or more doctors, are not **Alone** on the same task | That screen is redesigned |
| Of all the parts to press, people find under 80% in the soft pictures, or 10 points fewer than in the clear ones | Clear edges become the usual look |
| 2 or more patients look somewhere else first than at the ring on Home for their medicines (task 3) | Medicines gets its own place in the bottom bar |
| 2 or more people point at the same thing that does nothing | It becomes flat, or it starts to do something |
| 2 or more people hold the phone closer or ask for larger letters | The usual letters get larger |
| Fewer than 6 of 8 explain the ring, or the dot | It goes, a plain number takes its place |
| Anyone asks what a Hindi word means | It goes on the Hindi reader's list |

**After a new build:** copy the answer sheet and go on in the copy. Keep the answers for screens that did not change. Empty the fixed task for everyone who had the old build. The sheet then says how many more people this task needs. They must be new people, who have not seen the app.

**What this cannot prove.** Five people find about 84% of the problems that hit one person in three, but only about 4 in 10 of those that hit one in ten. Three doctors find about 67% of the first kind. It finds problems. It does not prove the app is safe, or that anyone will pay.

## Keep it clean

- **Consent:** the yes form, read aloud, signed or said. **Purpose:** only to improve the app. **Access:** only you. **Kept for:** 6 months 🟡, as in the interviews.
- The paper with a name on it is the yes form. Keep it apart from the task sheets, which carry only the code.
- No sound, no video, no photo of a person. A recording of the phone's screen is fine if they say yes, as it holds only made-up data.
- They use the made-up details from the card, never their own number or illness.
- A small fixed thank-you for patients is fine, the same for everyone, told before. Doctors get the one-page summary, as in the interviews. Spending is your decision.
- No medical advice. If someone asks about their own medicine, say that only their doctor can answer.
- The filled sheet stays in your private drive. This repo is public.
- For the lawyer: is the yes form enough under the DPDP Act, and does a test like this need an ethics committee if you want to publish the results or run it inside a hospital?

## Where the facts come from

- Five people, 31% each: [Nielsen Norman Group](https://www.nngroup.com/articles/why-you-only-need-to-test-with-5-users/). Working: 1 − 0.69⁵ = 84%, 1 − 0.69³ = 67%, 1 − 0.9⁵ = 41%.
- Older people, few tasks, cards, saying that the app is tested: [Nielsen Norman Group](https://www.nngroup.com/articles/usability-testing-older-adults/). Thinking aloud fails more often with frail older people: [Monash University](https://research.monash.edu/en/publications/why-and-how-think-alouds-with-older-adults-fail-recommendations-f/).
- What was already measured without people: [app-readability.md](../findings/app-readability.md).
