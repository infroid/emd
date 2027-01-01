// When to use a part, what to take instead, and how it is reached without a finger. build.mjs prints it on the page of each part
// and makes the section "Which part" out of it, so every rule stands here once.
//
// need: what somebody wants to do. use: when this part is right. not: { the other case: the part to take then }.
// reach: the keyboard and the screen reader. A part that only stands inside another one is in `inside`.
const g = (need, use, not = {}, reach = '') => ({ need, use, not, reach });
const PRESS = 'Tab, then Enter or space.';

export const guides = {
  // ---- to press
  Button: g('Do the next step', 'One filled button on a page, at most one quiet or second one beside it. A verb and what it acts on.', { 'Three or more equal things to do': 'Keys', 'A step inside a line of words': 'Link', 'On or off': 'Switch', 'While it is being sent': 'Wait takes the place of the button, so nobody presses twice' }, PRESS),
  Buttons: g('Put two buttons side by side', 'Two at most. The one people should take stands at the right.', { 'The words do not fit in one line': 'Two Buttons, one above the other' }),
  Key: g('Do a small thing that has a known sign', 'In a head, a message bar, beside a list. The sign has to be known: back, close, search, share, print.', { 'The sign needs its word': 'KeyItem or Button' }, `${PRESS} \`say\` is read out, and on a computer it shows by itself.`),
  Back: g('Go one page up', 'At the left of every head below a tab. `close` when something was begun and not saved.', { 'On the first page of a tab': 'nothing' }, PRESS),
  Keys: g('Offer four to eight things to do', 'All of one kind, each with a sign and one word.', { 'Two things': 'Buttons', 'Things known by name': 'Row' }),
  KeyItem: g('Choose one thing by sight', '`big` with an object, for what people know by its look: a tablet, a syrup, a meal.', { 'More than nine': 'Search and Row' }, `${PRESS} The tick is read as "pressed".`),
  Link: g('Lead on from inside words', 'At most three words, at the end of a line or a section.', { 'The next step of the page': 'Button' }, PRESS),
  Under: g('Open the list behind the hero', 'Right under a dial or a big number.', {}, PRESS),
  SosDome: g('Call for help', 'Only on the emergency page.', { Everywhere: 'the SOS Tab in the bar' }, 'Hold space or Enter as long as a finger would hold.'),
  // ---- lists
  Slab: g('Hold a list together', 'Two to about eight rows of one kind. It is the only raised thing round flat ones.', { 'One sentence': 'Note, without any box', 'Many of the same on a computer': 'Table' }),
  Row: g('Show one of many, known by its name', 'One kind of front for all rows: a face, an object, a day or a sign. At most two lines, and the second only for a fact about this one: when, where, how much, who asked.', { 'Known by its look': 'Ring or a big KeyItem', 'A name and a value, not to press': 'Fact' }, `The whole row is one target. ${PRESS} With \`off\` the second line says why.`),
  Facts: g('List names and values', 'At most five lines. The one that counts stands last, with `total`.', { 'Two to four numbers side by side': 'Numbers' }, 'Read as a list: "To pay, ₹500".'),
  Table: g('Compare many of the same', 'On a computer, from about eight rows on and at least three columns. Numbers at the right edge.', { 'Below 560 wide': 'it turns into Rows by itself: the first cell is the title, the last one the value', 'Fewer than three columns': 'Slab with Row' }, 'A head that sorts is a button and says "ascending" or "descending". The arrow keys go from line to line, Enter opens.'),
  Avatar: g('Show who it is', 'A face if there is one, else letters. For a place a sign.', { 'A thing': 'Obj' }),
  Faces: g('Show who is in it', 'Up to four, then a number.', { 'Who may see something until when': 'Row, one for each' }, '`label` says all the names.'),
  Who: g('Make a person the hero', 'On the page of a person, or before something is asked about them.', { 'One of many': 'Row' }),
  Leaf: g('Show a day in front of a row', 'For what is in the future or was a visit.', { 'A day that only informs': '`when` of the Row' }),
  More: g('Fold away what few people need', 'Closed at first. The title says what is inside.', { 'What nobody may miss': 'Note, never folded', 'A whole page of it': 'a Row that opens a page' }, 'Enter opens and closes, and says which.'),
  Timeline: g('Tell what happened, in order', 'When each step needs words or a time.', { 'Three to five known steps': 'Path', 'Pages of one task': 'Steps' }),
  Status: g('Say how one thing stands', 'Only when somebody has to do or know something.', { 'All is well': 'nothing at all', 'How far it is': 'Stages or Path' }, 'The word says it, the dot only helps.'),
  Note: g('Say one sentence that matters here', 'Beside what it is about, never in a box. Red only for danger. Not for how the app works.', { 'An answer to a press': 'Toast', 'About the connection': 'StateLine', 'Wrong in one field': '`error` of the Field' }, 'Red ones are read out at once.'),
  Pager: g('Go through a very long table', 'On a computer, from 50 rows on. It says how many there are in all.', { 'On a phone': 'load more by itself, and say when it ends', 'A list that somebody searches': 'Search first' }, `${PRESS} The new range is read out.`),
  Drop: g('Take a file on a computer', 'Lab reports, a list of patients, a scan. Says which kinds and how large. There is always a button too.', { 'On a phone': 'Button: take a photo, or choose a file' }, 'The button does the same as letting go of a file.'),
  Upload: g('Show how far a file is', 'One line for each, until the page is left. It says why it failed.', { 'Something without a size': 'Wait' }, 'Each change is read out, not each percent.'),
  Prose: g('Show whole paragraphs', 'What the law wants, what a doctor wrote, an article. Two to four Points above it say it in short.', { 'Anything shorter than three sentences': 'Points or Note' }, 'Real headings, so that a screen reader can jump.'),
  Tip: g('Explain a short word of the trade', 'On a computer, for staff: TAT, LOS, NPS.', { 'Something people must know': 'write it out', 'On a phone': 'write it out' }, 'Shows on focus too. Escape hides it.'),
  Points: g('Say two to four things in short', 'Each with a sign and at most six words.', { 'What happens after a yes': 'Signs' }),
  StateLine: g('Say that the connection is gone', 'Under the head, with the time of what is shown.', { 'Nothing could be loaded': 'Failed' }, 'Read out when it comes.'),
  Tick: g('Mark one of several as taken', 'Inside a Row or a Check.', { 'On its own': 'Check' }),
  Obj: g('Show a thing', 'One object stands for one thing, everywhere. From 44 px on.', { 'Something to do': 'Icon' }, 'Hidden from a screen reader: the word beside it says it.'),
  Icon: g('Show an action or a small sign', 'Next to a word, or in a Key with `say`.', { 'A thing': 'Obj' }, 'Hidden from a screen reader.'),
  // ---- numbers
  Dial: g('Make one number the hero', '`parts`: how much is done. `value` with `lo` and `hi`: a reading against its target. `plain`: any other number.', { 'More than one number': 'Rings or Numbers', 'A score': 'nothing: a ring is never a score' }, '`label` says it in words: "3 of 5 taken".'),
  MiniDial: g('Show the same small, at the end of a row', 'When the row is about something that gets done or runs out.', { 'Just a number': '`value` of the Row' }),
  Rings: g('Show up to nine things and how each stands', 'Medicines of a day, readings. `alert` lights up one key because something behind it needs a look, and `sub` says what: one at most on a page.', { 'Nothing to measure': 'Keys' }),
  Big: g('Make a reading the hero', 'With its unit and its time. Two values as "124/79".', { 'It has a part done': 'Dial' }),
  Numbers: g('Show two to four numbers side by side', 'Each with one word under it. The first one people would ask for stands first.', { 'More than four': 'Table or Facts' }),
  Track: g('Show how far, on a line', 'Stock, a file, a goal of the day.', { 'Steps with names': 'Path' }, '`label` says the share.'),
  DayBar: g('Show a day or a queue on one line', 'Slots of a doctor, doses of a day.', { 'Beds and rooms': 'Places' }),
  Range: g('Show one result against what is usual', 'In a row of a report or under a big number. Without a target leave it out and say so.', { 'Over time': 'Trend' }, '`label` says "inside your target".'),
  Stages: g('Show which step of how many', 'For a sample, a claim, an order, in a row.', { 'With names': 'Path' }),
  Trend: g('Show the course of one thing', 'With the band of its target. From about four readings on.', { 'In a row': 'Spark', 'Counts of each day': 'Bars' }, '`label` says what it shows: "Falling for a week".'),
  Bars: g('Compare days or weeks', 'Strong violet: reached the goal. Say under it which days they are and what the goal is.', { 'A course': 'Trend' }, '`label` says it in words.'),
  Beads: g('Show a week of habits', 'Seven beads, full, half or empty.', { 'More than two weeks': 'Bars' }),
  DoseDay: g('Show when a medicine is due', 'Morning, midday, evening, night, with how many.', {}, 'Read as one sentence, not as four numbers.'),
  // ---- moments
  Moment: g('Say that it is done', 'A page of its own after something large: booked, paid, signed. Under it the facts to write down, or nothing.', { 'After something small': 'Toast' }),
  Dish: g('Make a thing the hero', 'One object in a hollow, over one sentence.', { 'A person': 'Who' }),
  Empty: g('Say that there is nothing yet', 'What would stand here, and one button that fills it.', { 'A search without a hit': 'one line, and what else to try', 'It did not load': 'Failed' }),
  Failed: g('Say that it did not work', 'What happened, what is safe, one way on. No codes.', { 'In one field': '`error` of the Field', 'Only the connection, and there is a copy': 'StateLine' }, 'Read out at once. What was typed stays.'),
  NoPermission: g('Ask for the camera or the place again', 'After somebody said no. It says what it is for and how it goes without.', {}),
  Steps: g('Show how long a task is', 'From three pages on.', { 'What already happened': 'Timeline' }, 'Read as "Step 2 of 3".'),
  Way: g('Show that something is on its way', 'Home visits, medicines, a sample. Never more exact than what is known.', { 'It does not move': 'Path' }),
  Signs: g('Say what holds, or what happens then', 'Two or three signs before a yes: what is shared, until when, with whom.', { 'Something to press': 'Keys' }),
  Path: g('Show where an order or a claim stands', 'Three to five known steps, one of them now.', { 'Words for each step': 'Timeline' }),
  Loading: g('Show that a page is coming', 'In the shape of what comes, with one line that says what. After 2.4 seconds the line says that it takes longer, after 10 without an answer it becomes Failed.', { 'After a press': 'Wait' }, 'Says once what is being loaded.'),
  Wait: g('Say that a press is being worked on', 'In the place of the button. Says what: "Sending…".', { 'A whole page': 'Loading' }, 'Read out once.'),
  Done: g('Answer where the finger was', 'For 1.8 seconds, then the part is back.', { 'It can be undone': 'Toast' }),
  // ---- choices
  Pills: g('Choose from five to about ten short words', 'One, or several with `many`. The word "All" stands first in a filter.', { 'Two to four': 'Seg', 'More than ten': 'Picker or Search', 'Longer than three words': 'Row with a Tick' }, 'Each is a button that says "pressed".'),
  Switch: g('Turn something on or off, at once', 'It takes effect without a save.', { 'It takes effect with a button': 'Check', 'Two ways of seeing': 'Seg' }, 'Space turns it. Read as "Reminders, on".'),
  Seg: g('Switch between two to four views', 'The same thing seen in another way: day, week, month.', { 'More than four': 'Pills' }, PRESS),
  Check: g('Agree to a sentence', 'Never ticked before the person does it. One sentence, one tick.', { 'Turns something on at once': 'Switch' }, 'Space ticks it.'),
  Month: g('Choose a day some weeks away, or several in a row', 'Days that are full look different from days that are closed. With `to` the first press begins, the second one ends.', { 'This week': 'Days' }, 'Each day says its state: "19 June, full".'),
  Days: g('Choose one of the next days', 'Five to seven in one groove, today first.', { 'Later than two weeks': 'Month' }),
  Times: g('Choose a time that is free', 'In the row of its part of the day. What is taken is struck through.', { 'Any time at all': 'Wheels' }),
  Stepper: g('Change a small number', 'Up to about ten steps. It stands still at its ends.', { 'A large number': 'Field with `after`', 'About how much': 'Slider' }, 'Two buttons, "Less" and "More". The number is read out.'),
  Slider: g('Say about how much', 'How bad a pain is. Always with the number or a word over it.', { 'An exact number': 'Stepper or Field' }, 'Left and right arrow, one step each.'),
  Wheels: g('Choose any time or day', 'On a phone, in a Sheet.', { 'Only some are free': 'Times' }),
  Field: g('Type something', 'The name stays above it. `hint` is an example, and only if the name is not enough. `before` and `after` hold what is fixed: +91, mg/dL, years. `done` says what was found.', { 'The answer is on a list': 'Picker', 'One of a few': 'Pills or Seg' }, 'The name, the unit and the line under it are read out. A wrong one says so.'),
  Picker: g('Choose from a list', 'It looks like a field and opens a sheet.', { 'Two to ten': 'Seg or Pills', 'More than about 15': 'Search first in that sheet' }, `${PRESS} Reads its name and what is chosen.`),
  Search: g('Find one of many', 'From about ten on. The hint says what can be found.', { 'It narrows down by kind': 'Pills under it' }, 'The hint is its name for a screen reader.'),
  Otp: g('Type a code', 'Filled in by itself where the phone can. The last digit sends it.', {}, 'One field, not six. The code may be pasted.'),
  // ---- care
  Qr: g('Let somebody scan', 'With the code in letters under it, for when the scanner fails.', {}, '`label` says what it is.'),
  BodyMap: g('See the own body, and choose a part of it', 'Only on the body page. An amber dot says where there is something to ask a doctor about. It names no illness.', { 'A list is asked for': 'Row with an Obj', 'One organ as a sign': 'Obj' }, 'Each part with a dot is a button, and is read with what there is to ask.'),
  Figures: g('Ask whose body to show', 'Once, on the body page, when nobody has said it. The answer stays on this phone, the round key in the head changes it.', { 'The sex is known': 'nothing, show that body' }, 'Two buttons, read as "Woman" and "Man".'),
  Views: g('See the same thing in five to about eight ways', 'When a picture tells more than its name: the body with its muscles, its bones. An amber dot says where to look.', { 'Two to four, or words are enough': 'Seg', 'Choosing one of many things': 'Pills' }, PRESS),
  Places: g('See at a glance what is free', 'Beds, rooms, counters. Each state has a sign of its own.', { 'More than about 40': 'one ward at a time, with Seg' }, 'Read as "A3, free".'),
  Paper: g('Show a prescription or a letter as it prints', 'With name, number and signature. White in the dark look too.', { 'To work with it': 'Row and Facts' }),
  Bubble: g('Show a message', 'Mine pressed in at the right, theirs raised at the left.', { 'From the app itself': 'Note or When' }),
  TalkBar: g('Write a message', 'At the bottom of a talk: add, type, send.', {}),
  Face: g('Show the other person in a call', 'With `Self` small in a corner.', {}),
  Finder: g('Scan or take a picture', 'With a way to type it instead.', {}),
  // ---- frame
  Screen: g('Begin a page on a phone', 'It holds a Head or BigHead, a Page, and a TabBar or a Foot.', { 'From 900 wide': 'Wide' }),
  Head: g('Name a page below a tab', 'Back, the name, at most two keys. Under the name whose it is or which day, or nothing.', { 'The first page of a tab': 'BigHead' }, 'The name is the heading of the page.'),
  BigHead: g('Name the first page of a tab', 'Who or where, and one key.', { 'Any page below': 'Head' }),
  Section: g('Name a group', 'Two or three words. An action at its end only if there is more to see.', { 'One group on the page': 'no name at all' }, 'A heading, so that a screen reader can jump.'),
  Foot: g('Keep the next step in reach', 'At the bottom of a page that has one. `note` says what is missing or what it costs.', { 'Pages of a tab': 'the bar stands there' }),
  TabBar: g('Move between the four places of an app', 'Always the same four, with SOS in the middle of the patient app.', { 'On a computer': 'Rail' }, 'Says which one is open.'),
  Wide: g('Begin a page on a computer', 'From 900 wide: a Rail and a WideMain.', { Narrower: 'Screen' }),
  Rail: g('Move between places on a computer', 'The same places as the bar of the phone, in the same order.', {}),
  WideHead: g('Name a page on a computer', 'Name, at most three numbers of the day, one filled button.', {}),
  Panes: g('Put two or three columns side by side', 'A list and the open one beside it. The list never leaves.', { 'One thing to read': 'one Pane' }),
  Sheet: g('Ask or show something over the page', 'One question, or one short list. A tap beside it means no.', { 'More than one screen high': 'a page', 'Three or more small actions': 'Menu' }, 'The focus stays in it. Escape closes it, if it can be closed.'),
  Menu: g('Offer rare actions', 'Behind the three dots, at most six. What destroys stands last, in red.', { 'What people do often': 'Key or Button' }, 'Tab goes from one to the next, Escape closes it.'),
  Toast: g('Answer a press', 'For 2.6 seconds, for 5.2 with an "Undo", three times as long with a screen reader. Never the only place for something important.', { 'It has to be read': 'Note or Moment' }, 'Read out without taking the focus.'),
};

// parts that only stand inside another one
export const inside = {
  Fact: 'Facts', TableHead: 'Table', Line: 'Table', Cell: 'Table', Stop: 'Timeline', Point: 'Points', DiscNumber: 'Dial', DiscTitle: 'Dial', DiscSmall: 'Dial', DiscAction: 'Dial', Ring: 'Rings', Num: 'Numbers', Spark: 'Row',
  Sign: 'Signs', Station: 'Path', Spin: 'Wait', Pill: 'Pills', SegItem: 'Seg', Day: 'Days', Time: 'Times', Wheel: 'Wheels', Place: 'Places', Figure: 'Figures', View: 'Views', When: 'a talk, between Bubbles', Self: 'Face', Page: 'Screen', Tab: 'TabBar or Rail', WideMain: 'Wide', Count: 'WideHead', Pane: 'Panes', SheetFoot: 'Sheet', MenuItem: 'Menu',
};

// designed here, and not in the apps yet. Take a line out when it is built.
export const soon = {
  Tip: 'the whole part. In the apps only a Key shows its name like this',
  Field: '`before`, `after`, `done` and `off`', Picker: '`done` and `off`', Month: '`to`: several days in a row', Row: '`off`', Pills: '`off` of a Pill', KeyItem: '`off`', Check: '`off`', Slider: '`off`',
};
export const soonAll = ['The look with the mouse over a part. The apps have at rest, focus, pressed, chosen and off, and with the mouse only the name of a Key and the arrow of a column.', '"Clear edges" by itself when the device asks for more contrast. In the apps it is a switch in the settings.'];
