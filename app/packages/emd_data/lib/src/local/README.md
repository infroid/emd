# What stays on the phone

Readings, doses, how many are left, reminders, the answers of the morning brief, steps to do. They never go to a server by themselves. The person can
send one page to a doctor (`shareDoctorView` in `areas/rights.dart`) or switch on a backup later.

Each file is one or two Riverpod notifiers that hold plain types of `emd_core` in memory. The rules (which dose a time belongs to, when a value is
old, when a topic needs a look) are in `emd_core`, not here.

**Not kept yet:** closing the app forgets everything. To keep it, load in `build()` and save in the methods, over an encrypted database (`drift` was
planned). No screen changes. One thing stays already: how often each part of the patient app was opened (`shared/uses.dart` there), in the plain
settings of the phone. They are not encrypted, so nothing about health goes in them.

`samples/` is the made-up history of the made-up person of the mock. With a real server (`EMD_API`) the phone starts empty.
