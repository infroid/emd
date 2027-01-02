# The look: one sheet of soft material

The whole app is one sheet, lit from the top left. A screen asks or answers **one** question. The answer is large, everything else is
quiet. **Show it, then name it:** a dial, a face, an object or a line does the telling, one to three words give it a name.
The design itself, with a page to tap through, is `mockup/neu`. This is its version in Flutter.

## Rules

1. **One question, one hero, one filled button.** The hero is a dial, a big number, a person or a sentence. If two things compete, one
   moves a tap deeper: into a sheet, a menu or `EmdMore`.
2. **Raised means: press me.** A part that only tells something is flush with the sheet or lies in a dish. The one exception is a slab that
   holds a list. At most 6 raised parts before scrolling, a group counts as one. Never a raised part in a raised part. In bright sun these soft
   edges cannot be seen, so "Clear edges" (`EmdTheme.clearEdges`) draws a line of 3 to 1 around all that can be pressed. A new part that is
   pressed and draws its own `Relief` passes `edge: context.keyEdge`.
3. **A ring means one of two things.** Filled: how much is done (doses, steps of a task). A bead on a band: a reading against its target. All
   other numbers (time left, stock, a count, an age, a price) have no ring: `EmdDial.plain`, or no `fill` in `EmdRings`. Without a target there
   is no band, because there is nothing to compare with.
4. **Known by sight: side by side** (`EmdRings`, `EmdKeys.big`). **Known by name: a list** (one `EmdSlab` with `EmdRow`s, one kind of front for all).
5. **When all is well there is no colour.** Violet: act or chosen. Amber: keep an eye on this. Red: emergency, overdue, destroys something.
   At most 4 amber or red words. Never colour or shadow alone: a dot, a tick or a word goes with it.
6. **An object stands for one thing, everywhere** (table below). It takes the place of words. Line icons are for actions.
7. **Space instead of boxes.** `Gap` 16 inside a group, `Gap.group` 32 between groups. `EmdSection` brings its own.
8. **A row that opens something ends in an arrow, a date or a small dial.** One that acts at once has none and is violet (`acts`).
9. **Every press answers.** Done: a toast with a tick, or `SaidFor` where the finger was. Called off: a toast with its own icon. Failed: red words and what to do.
10. **At least 48 high and wide for a finger** (`EmdSpace.target`).

`emd_test` counts all this on every screen (`LookCount`).

## Parts

| To do this | Use | In `mockup/neu` |
|---|---|---|
| A page | `EmdPage` with `EmdHead` and `BackKey`, `EmdBigHead` on a tab, actions in `EmdFoot` | `MHeader`, `MLargeHead`, `.scroll`, `Foot` |
| Hero | `EmdDial.parts` or `.share` (what is done), `.gauge` (a reading and its target), `.plain` (anything else) with `DiscTitle`, `DiscSmall`, `DiscNumber`, `DiscAction`; `EmdBig`; `EmdWho`, `small` above many keys; `Words.title` | `Dial`, `Big`, `Who`, `h2.say` |
| A line under the hero that opens a list | `EmdUnder` | `.under` |
| Finished, or one object and one sentence | `EmdMoment`, `EmdDish` | `Moment`, `.dish` |
| Small dials side by side, one at the end of a row. `alert` lights one up when something behind it needs a look, `sub` says what | `EmdRings`, `EmdMiniDial.end` | `Rings`, `Dial mini` |
| The body, with parts to choose | `BodyStage` of `emd_body3d`, only in the patient app | `OrFigure` |
| The same thing seen in several ways, such as the body with its muscles or bones | `EmdViews` with `ViewItem`s, `WatchDot` where something needs a look | |
| Things to press, by sight | `EmdKeys`, `EmdKeys.big` | `Keys`, `Keys big` |
| What holds, not to press | `EmdSigns` (no disc: what looks like a key has to be one) | `Signs` |
| From one side to the other | `EmdWay` | `Way` |
| Where an order or a claim stands | `EmdPath`; with more words `EmdTimeline`; steps of a task `EmdSteps` | `Path`, `Line`, `Steps` |
| When a medicine is due | `EmdDoseDay` | `DoseDay` |
| A list | `EmdSection`, `EmdSlab`, `EmdRow` with `obj`, `lead: EmdAvatar`, `lead: EmdLeaf` (`.icon` without a date) or `icon`; `fact` for what to choose by, `valueSub` for one word under the value, `under` for a line that needs more than `sub` | `SectionLabel`, `Slab`, `MRow` |
| Words with a few pieces that stand out | `WordParts` | `<b>` in a line |
| Facts | `EmdFactLines` (name and value), `EmdFacts` (2 to 4 numbers) | `KV`, `Facts` |
| Faces | `EmdAvatar`, `EmdFaces` | `Avatar`, `Faces` |
| Press | `EmdButton`, `.secondary`, `.quiet`, `.danger`; side by side `EmdButtons`; round `EmdKey`; `WordLink` | `MButton`, `.btns`, `MIconBtn` |
| Choose | `EmdSeg` 2 to 4, `EmdPills` more, `EmdRow(picked:)`, `EmdDays`, `EmdTimes` (with `partOf` behind sun and moon), `EmdStepper`, `EmdSwitch`, `EmdSlider`, `EmdCheck` for consent | `MSeg`, `Pills`, `Days`, `Times`, `Stepper`, `MSwitch`, `MCheck` |
| Type | `EmdField`, `EmdSearch`, `EmdOtp`; a list or a time instead of a keyboard: `EmdPicker` with `context.askOne` (`obj` for pictures), `askTime`, `askDay` | `MField`, `MSearch`, `OtpFields` |
| Show a value | `EmdTrack`, `EmdTrend`, `EmdSpark`, `EmdBars`, `EmdBeads` | `Track`, `Trend`, `Spark`, `Bars`, `Beads` |
| Say | `EmdNote` (a sentence, never a box), `EmdPoints`, `EmdStatus`, `EmdStateLine`, `context.toast` | `MBanner`, `Points`, `MStatus`, `StateLine`, `MToast` |
| Fold away | `EmdMore`, `showEmdMenu`, `EmdSheet` with `context.sheet` | `MDisclosure`, `MMenu`, `BottomSheet` |
| Ask before something that cannot be undone | `EmdSheet` with `EmdSigns` for what happens, one `EmdButton.danger` and `EmdButton.quiet` | `ConfirmSheet` |
| Nothing here, no permission | `EmdEmpty`, `EmdNoPermission` | `StateEmpty`, `StatePerm` |
| Messages | `EmdPage(fromEnd: true)` with `EmdHead(face:)`, `EmdBubble`, `EmdWhen`, `EmdTalkBar` | `Bubble`, `.talk` |
| Call and camera | `EmdNight`, `EmdFace`, `EmdSelf`, `EmdFinder`, `EmdFinder.wide` for your own picture | `.night`, `.finder` |
| QR code | `EmdQr` | `Qr` |
| A day, a ward or a store on one line | `EmdDayBar` with `BarPart`s | |
| Where one result lies against its usual range | `EmdRange` | |
| How far a sample, a claim or an order is | `EmdStages` | |
| A board of beds, rooms or counters | `EmdPlaces` with `EmdPlace`s; each `PlaceState` has a mark of its own, not only a colour | |
| Many of the same | `EmdTable` with `EmdCol` and `EmdCell`: a table on a computer, the rows of a list on a phone. A column with `by` can be sorted. From 50 lines on it brings its own `EmdPager`, 25 on a page, and the list of a phone grows while somebody scrolls. Its words come from `TableScope`, once for each app | |
| Take a file, on a computer | `EmdDrop`; on a phone `EmdButton.secondary`. The staff apps use `FileBox`, which does both and sends the file | |
| How far a file is | `EmdUpload` in an `EmdSlab`: on its way, there, or not and why | |
| Whole paragraphs: a letter, what the law wants | `EmdProse` with `ProsePart`s. Shorter than three sentences: `EmdNote` or `EmdPoints` | |
| The name of a round key | `EmdKey` shows its `label` by itself, under the mouse and with the keyboard (`EmdTip`) | |
| A computer | `WideScope` says that there is room (from 900). `EmdRail` holds the places, `EmdWideHead` the numbers and actions, `EmdPanes` the columns. A page without a wide layout stays in a column (`FitColumn`) | |

A new part gets a file in `lib/src/parts`, a line in `lib/emd_ui.dart`, an entry in `test/gallery.dart` and a row here.

## Objects

| Meaning | `Obj` |
|---|---|
| Your records · a paper or report · file to keep · share or send | `records` · `report` · `pdf` · `share` |
| Backed up · add a paper | `upload` · `camera` |
| Tests · scans · visits and notes · hospital stay · vaccines · readings | `lab` · `xray` · `stethoscope` · `bed` · `vial` · `heartmonitor` |
| The body, conditions · medicines in general · one medicine | `mannequin`, or the organ or reading it is about · `pillbottle` · `medicineObj(form)` |
| Skin · mood and thoughts · hormones · cancer care | `skin` · `mind` (`brain` is the organ and the nerves) · `thyroid` · `ribbon` |
| Heart rate · blood pressure · glucose · weight · steps · temperature | `measureObj(measure)` |
| Hospital or clinic · pharmacy · home · place | `hospital` · `shop` · `home` · `pin` |
| Date or visit · time, how long · times of day | `calendar` · `clock` · `DayPart.obj` |
| Protected, checked · closed, open · who may see it, a consent · who saw it | `shield` · `lock` `unlock` · `key` · `seen` (`eye` is the body part) |
| You · Medical ID, your details · ABHA · insurance | `user` or your face · `idcard` · `abha` · `insurance` |
| Proof of who you are | `fingerprint` (Aadhaar) · `mobile` · `licence` · `pan` |
| Bill or claim · money, refund · card · bank | `receipt` · `cash` · `card` · `bank` |
| Order · parcel · on its way · done | `bag` · `box` · `scooter` · `tick` |
| Family, contacts · children · help, the control room of an SOS · call · letter, complaint | `people` · `child` · `headset` · `phone` · `letter` |
| SOS · a crew that is named · an alert, a reminder · food, meal plan · drinking water | `sos` · `ambulance` · `bell` · `calorie` · `water` |
| Video visit · advice, message | `video` · `chat` |
| Law, rules and your rights · report misuse · delete · language | `scales` · `flag` · `bin` · `translate` |
| Take a photo · picture · this phone · scan a code · watch | `camera` · `photo` · `mobile` · `scan` · `watch` |
| Better, same, worse · dizzy, shaky, sick | `smile` `neutral` `sad` · `dizzy` `sweat` `queasy` |

A part of the body has the shape and the colour that it has in a person (`BOOK.md` in `design-system/`, "Icons and objects").
All are drafts until a clinician has looked at them.

No red cross on white and no white cross on red (Geneva Conventions Act 1960, India). A lawyer has to confirm.
