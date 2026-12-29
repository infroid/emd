# Compared with Neumorphism UI

As of 29 December 2026. Aman asked whether our design was inspired by
[Neumorphism UI](https://demo.themesberg.com/neumorphism-ui/html/components/all.html) of Themesberg, and to use it for ideas and for a more
detailed design system.

**Not used before.** Nothing in the repository or in the notes points to it. Our look came from Aman's choice between three looks of our own
on 28 December 2026. Both belong to the same style, soft shapes that rise out of one sheet, so they look related.

**Used now, for ideas only.** All 22 sections of its page were gone through, and the source of version 1.0.0. It is made with Bootstrap 4 and
has the MIT licence, so taking from it would be allowed with its notice. No code, picture or text was taken.

## Where the two differ

| | Neumorphism UI | Ours |
|---|---|---|
| Ground | lilac grey `#e6e7ee` | near white, neutral `#f1f1f3`, as Aman asked |
| Edge of a field against the ground | 1.15 to 1 | 3.5 to 1 |
| Yellow words | 1.5 to 1 | 6.9 to 1 (amber words) |
| Grey words, the lightest one used | 2.0 to 1 | 6.7 to 1 |
| Shadow against the ground | 1.6 to 1 | 1.4 to 1, so it is never the only sign, and there is "Clear edges" |
| Dark look | none in the free version | every part |
| Colours | one for each meaning, eight in all | violet, and amber and red only when something is wrong |
| Made for | web pages that sell something | apps that people use when they are ill or in a hurry |

The contrasts are worked out with the formula of WCAG 2 from the colours in both sources. It asks for 4.5 for words and 3 for edges.

## What we took over as an idea

| There | Here |
|---|---|
| Every control shown in each of its states | The cards "States": at rest, mouse over, focus, pressed, chosen, off |
| Hover | A look for the mouse for every part, on computers only |
| Tooltips | A round `Key` shows its name on a computer. `Tip` for short words of the trade |
| Pagination | `Pager`, with "26 to 50 of 312" instead of a row of page numbers |
| Input groups, with an icon or a unit | `before` and `after` of a `Field` |
| Valid and disabled fields | `done` and `off` of a `Field` and a `Picker` |
| File input | `Drop` and `Upload` |
| Date from and to | `Month` with `to` |
| Typography | `Prose` for long text |
| Login and register | The template `SignInPage`, without a password |
| Its page of all parts | 14 page templates with numbers that say what goes where |

## What we left out, and why

| There | Why not |
|---|---|
| Carousel | It hides what matters and moves by itself |
| Breadcrumbs | Our pages are at most three levels deep. The way back and the head say where one is |
| Boxed alerts in seven colours | A sentence beside what it is about (`Note`), an answer to a press (`Toast`). No box, no green for "all is well" |
| Number badges | A dot says that there is something new, the list says how much |
| Pricing, blog and call-to-action cards, social buttons | They sell. They would belong on the landing page, not in the apps |
| Animated and loading buttons, striped progress | Nothing moves by itself. `Wait` takes the place of a button that works |
| Popover, split button | `Menu`, `Sheet` and `Tip` do this |
| Accordion | We have it: `More` |

## Still open

- Built in the staff apps on 30 Dec 2026, after Aman's yes: page numbers and sorting for long tables, the drop area, the progress of a file, long
  text, and the names of round keys. The rest of what is new is only designed. The list is the section "Not in the apps yet" of the design
  system (`soon` in `design-system/guide.mjs`).
- The edge of a raised part was measured on real pictures of the app as 1.27 to 1 (PR #15). Whether people find the keys in the sun can only be
  tested with people.
