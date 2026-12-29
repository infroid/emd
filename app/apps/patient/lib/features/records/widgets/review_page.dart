import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';
import '../review_controller.dart';
import '../upload_controller.dart';
import 'category_sheet.dart';
import 'check_sheet.dart';
import 'review_fields.dart';

/// What was read from the paper, first what the reader was not sure of. The person checks it, then it is saved.
class ReviewPage extends ConsumerWidget {
  const ReviewPage(this.draft, {super.key, required this.onBack});
  final RecordDraft draft;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, review = ref.watch(reviewProvider(draft.id));
    final open = draft.fields.where(review.isOpen).length, twin = review.keepBoth ? null : draft.possibleDuplicate;
    return EmdPage(
      head: EmdHead(
        w.recordsCheckTitle,
        leading: BackKey(onPressed: onBack),
        trailing: [
          Builder(
            builder: (key) =>
                EmdKey(EmdIcons.threeDots, label: w.recordsMenu, onPressed: () => _menu(context, key, ref)),
          ),
        ],
      ),
      foot: EmdFoot(
        note: open == 0 ? null : w.recordsDraftsNote,
        children: [
          EmdButton(
            review.saving
                ? w.recordsSaving
                : open == 0
                ? w.recordsSave
                : w.recordsSaveOpen('$open'),
            onPressed: review.saving ? null : () => savePaper(context, ref, draft.id),
          ),
        ],
      ),
      children: [
        Words.title(open == 0 ? w.recordsIsItRight : w.recordsPleaseCheck(open), center: true),
        const Gap.s(),
        Words(w.recordsNotSaved, center: true, tone: Tone.muted),
        const Gap(),
        OpenFields(draft, review, onCheck: (f) => _check(context, ref, f)),
        if (twin != null)
          EmdStateLine(
            w.recordsTwin,
            icon: EmdIcons.files,
            tone: Tone.warn,
            action: w.recordsLook,
            onAction: () => _twin(context, ref, twin),
          ),
        EmdSection(open == 0 ? w.recordsOnPaper : w.recordsReadClearly),
        ReadFields(draft, review, onCheck: (f) => _check(context, ref, f)),
        EmdSection(w.recordsSavedWith),
        _kept(context, ref, review),
      ],
    );
  }

  Widget _kept(BuildContext context, WidgetRef ref, Review review) {
    final w = context.words, category = review.category ?? draft.suggestedCategory, file = draft.file;
    final own = category != draft.suggestedCategory, wrong = review.wrong.containsKey('category');
    return EmdSlab(
      children: [
        if (file != null)
          EmdRow(
            w.recordsTheOriginal,
            obj: Obj.pdf,
            sub: w.recordsUnchanged,
            onPressed: () => ref.read(phoneToolsProvider).openPage(Uri.parse(file.url)),
          ),
        EmdRow(
          category == null ? w.recordsSaveUnder : context.categoryName(category),
          obj: category == null ? Obj.records : categoryObj(category),
          sub: category == null || wrong ? w.recordsChoose : (own ? w.recordsYourChoice : w.recordsSuggested),
          subTone: category == null || wrong ? Tone.bad : Tone.muted,
          onPressed: () => _category(context, ref),
        ),
      ],
    );
  }

  Future<void> _check(BuildContext context, WidgetRef ref, RecordDraftField f) async {
    final w = context.words, review = ref.read(reviewProvider(draft.id));
    final value = await context.sheet<String>(
      (_) => CheckSheet(f, value: review.valueOf(f), original: draft.file?.url),
    );
    if (value != null && context.mounted) {
      ref.read(reviewProvider(draft.id).notifier).check(f.id, value);
      if (value == (f.value ?? '')) context.toast(w.recordsCheckedByYou);
    }
  }

  Future<void> _category(BuildContext context, WidgetRef ref) async {
    final suggested = draft.suggestedCategory, chosen = ref.read(reviewProvider(draft.id)).category ?? suggested;
    final id = await askCategory(context, chosen: chosen, suggested: suggested);
    if (id != null) ref.read(reviewProvider(draft.id).notifier).choose(id);
  }

  Future<void> _twin(BuildContext context, WidgetRef ref, RecordRef twin) async {
    final w = context.words;
    final open = await context.sheet<bool>(
      (sheet) => EmdSheet(
        title: w.recordsTwin,
        sub: w.recordsTwinSub,
        foot: [
          EmdButton.secondary(w.recordsOpenSaved, onPressed: () => sheet.closeSheet(true)),
          EmdButton.quiet(w.recordsKeepBoth, onPressed: () => sheet.closeSheet(false)),
        ],
        children: [
          EmdRow(twin.title, lead: twin.date == null ? null : context.leafOfDay(twin.date!), sub: twin.issuer),
        ],
      ),
    );
    if (open == null || !context.mounted) return;
    open ? context.open('recordDetail', {'id': twin.id}) : ref.read(reviewProvider(draft.id).notifier).keepBoth();
  }

  void _menu(BuildContext context, BuildContext key, WidgetRef ref) {
    final w = context.words;
    showEmdMenu(
      key,
      close: FrameWords.of(context).close,
      items: [
        MenuItem(
          w.recordsAsPaper,
          icon: EmdIcons.fileEarmarkLock,
          onPressed: () => savePaper(context, ref, draft.id, originalOnly: true),
        ),
        MenuItem(w.recordsDiscard, icon: EmdIcons.trash, danger: true, onPressed: () => _discard(context, ref)),
      ],
    );
  }

  Future<void> _discard(BuildContext context, WidgetRef ref) async {
    final w = context.words, below = Navigator.of(context).context;
    try {
      await ref.read(uploadProvider.notifier).discard(draft.id);
      if (!context.mounted || !below.mounted) return;
      context.back<void>();
      below.toast(w.recordsDiscarded, kind: ToastKind.news);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }
}

/// Saves the paper, with the values or without them. Asks where it belongs when nobody knows.
Future<void> savePaper(BuildContext context, WidgetRef ref, String draftId, {bool originalOnly = false}) async {
  final provider = reviewProvider(draftId), upload = ref.read(uploadProvider.notifier);
  final known = ref.read(provider).category ?? ref.read(recordDraftProvider(draftId)).value?.suggestedCategory;
  final category = known ?? await askCategory(context);
  if (category == null || !context.mounted) return;
  try {
    final record = await ref.read(provider.notifier).save(category, originalOnly: originalOnly);
    if (record != null && context.mounted) upload.filed(record);
  } on Failure catch (e) {
    if (context.mounted) context.toastFailure(e);
  }
}
