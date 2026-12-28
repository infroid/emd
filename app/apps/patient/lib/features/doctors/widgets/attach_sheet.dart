import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/older.dart';
import '../../../shared/visit_words.dart';
import '../chat_controller.dart';
import 'talk.dart';

enum Attachment { photo, record, pdf }

/// What to send. A photo or a PDF goes out as soon as it was chosen, and the sheet says so. A record asks first until when.
Future<Attachment?> askAttachment(BuildContext context, String doctor) => context.sheet<Attachment>((context) {
  final w = context.words, photo = context.say.size(photoLimit), pdf = context.say.size(pdfLimit);
  KeyItem item(Attachment what, Obj obj, String name, String sub, String say) =>
      KeyItem(name, obj: obj, sub: sub, say: say, onPressed: () => context.closeSheet(what));
  return EmdSheet(
    title: w.doctorsSendFile,
    sub: w.doctorsSendFileWhy(doctor),
    children: [
      EmdKeys.big([
        item(Attachment.photo, Obj.photo, w.doctorsPhoto, photo, w.doctorsSayPhoto(photo)),
        item(
          Attachment.record,
          Obj.report,
          w.doctorsRecord,
          w.doctorsViewOnly,
          '${w.doctorsRecord}, ${w.doctorsViewOnly}',
        ),
        item(Attachment.pdf, Obj.pdf, w.doctorsPdf, pdf, w.doctorsSayPdf(pageLimit, pdf)),
      ]),
    ],
  );
});

/// Which of the person's records.
Future<HealthRecord?> askRecord(BuildContext context) => context.sheet<HealthRecord>((_) => const _RecordSheet());

class _RecordSheet extends ConsumerWidget {
  const _RecordSheet();
  static const _newest = (category: null, sort: RecordSort.newest);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.doctorsPickRecord,
      children: [
        AsyncView(
          ref.watch(recordsProvider(_newest)),
          onRetry: () => ref.invalidate(recordsProvider(_newest)),
          builder: (context, page) => page.items.isEmpty
              ? EmdEmpty(w.doctorsNoRecords, obj: Obj.records)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EmdSlab(
                      children: [
                        for (final r in page.items)
                          EmdRow(
                            r.title,
                            sub: r.date == null ? null : context.say.date(r.date!, year: true),
                            obj: Obj.report,
                            onPressed: () => context.closeSheet(r),
                          ),
                      ],
                    ),
                    if (page.next != null) Older(() => ref.read(recordsProvider(_newest).notifier).more()),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Who gets which record until when. The answer is exactly the moment that was shown. Null: nothing is sent.
Future<DateTime?> askOpenUntil(BuildContext context, HealthRecord record, {required String to}) =>
    context.sheet<DateTime>((_) => _OpenUntilSheet(record, to: to));

class _OpenUntilSheet extends ConsumerStatefulWidget {
  const _OpenUntilSheet(this.record, {required this.to});
  final HealthRecord record;
  final String to;

  @override
  ConsumerState<_OpenUntilSheet> createState() => _OpenUntilSheetState();
}

class _OpenUntilSheetState extends ConsumerState<_OpenUntilSheet> {
  var _days = 7;

  @override
  Widget build(BuildContext context) {
    final w = context.words, title = widget.record.title, to = widget.to;
    final until = ref.watch(nowProvider).add(Duration(days: _days));
    return EmdSheet(
      title: w.doctorsSendThis(title),
      sub: w.doctorsSendRecordWhy(to),
      foot: [
        EmdButton(w.doctorsSendTo(shortName(to)), onPressed: () => context.closeSheet(until)),
        EmdButton.quiet(w.cancel, onPressed: context.closeSheet<DateTime>),
      ],
      children: [
        EmdWay(
          from: WayEnd(w.doctorsYou, icon: EmdIcons.person),
          to: WayEnd(shortName(to), pic: pictureOf(to), initials: initialsOf(to)),
          ride: Obj.report,
          at: 0,
          label: w.doctorsSayWayTo(title, to),
        ),
        const Gap(),
        EmdSeg(
          label: w.doctorsOpenFor,
          options: [
            (1, w.doctorsHours(24)),
            for (final days in const [7, 30]) (days, w.doctorsDaysOpen(days)),
          ],
          chosen: _days,
          onChanged: (days) => setState(() => _days = days),
        ),
        const Gap(),
        // for a lawyer to confirm: a record in a chat can not be taken back before its end, the server has no call for it
        EmdNote(w.doctorsOpenUntil(context.byWhen(until)), icon: EmdIcons.clock),
      ],
    );
  }
}
