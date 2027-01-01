import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'sample_desk.dart';

/// Which files a page can use.
enum FileKinds {
  scan(['pdf', 'jpg', 'jpeg', 'png'], 'PDF, JPG, PNG'),
  list(['xlsx', 'xls', 'csv'], 'Excel, CSV');

  const FileKinds(this.endings, this.names);
  final List<String> endings;
  final String names;
}

/// Carries a file away, and says how much of it is out. **Pretend:** nothing leaves the computer, `app/OPEN.md` says what a server needs.
final fileDeskProvider = Provider(FileDesk.new);

class FileDesk {
  FileDesk(this._ref);
  final Ref _ref;

  Stream<double> send(DeskFile file) async* {
    const steps = 4;
    for (var i = 1; i <= steps; i++) {
      await askPretend(_ref, 'FileDesk');
      yield i / steps;
    }
  }
}

/// One file that somebody at work adds. On a computer it can be let go anywhere on the page, on a phone there is a button. Then the file takes
/// this place, with how much of it is sent, until somebody takes it out again.
class FileBox extends ConsumerStatefulWidget {
  const FileBox(this.words, {super.key, this.kinds = FileKinds.scan, required this.onSent, this.onGone, this.button});

  /// What to let go here: "Drop the patient list here".
  final String words;
  final FileKinds kinds;

  /// The file is there. What this throws is said beside the file, like a failure on the way.
  final Future<void> Function(DeskFile file) onSent;

  /// Somebody took out a file that was there already.
  final VoidCallback? onGone;

  /// What the button of the phone says: "Add the missing paper". Null when the page has a button of its own, which calls
  /// [FileBoxState.choose].
  final String? button;

  static const megabytes = 10;

  /// The page shows a place to let go of a file, not only a button.
  static bool drops(BuildContext context, WidgetRef ref) =>
      MediaQuery.sizeOf(context).width >= WideScope.from && ref.watch(computerFilesProvider).takesDrops;

  @override
  ConsumerState<FileBox> createState() => FileBoxState();
}

/// The file in the box, and how far it is.
@immutable
class _Load {
  const _Load(this.file, {this.state = UploadState.going, this.share = 0, this.fault = '', this.again = false});
  final DeskFile file;
  final UploadState state;
  final double share;
  final String fault;

  /// Trying again can help.
  final bool again;
}

class FileBoxState extends ConsumerState<FileBox> {
  late final StreamSubscription<FileDrag> _drags;
  bool _over = false;
  _Load? _load;

  /// Which sending this is. What an older one still says is not heard.
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    _drags = ref.read(computerFilesProvider).drags.listen(_drag);
  }

  @override
  void dispose() {
    unawaited(_drags.cancel());
    super.dispose();
  }

  void _drag(FileDrag drag) {
    // under a sheet or another page: not for this box
    final mine = ModalRoute.isCurrentOf(context) ?? true;
    final over = mine && drag.step == DragStep.over;
    if (over != _over) setState(() => _over = over);
    if (!mine || drag.step != DragStep.dropped) return;
    if (drag.files.length > 1) return context.toast(context.words.fileOneOnly, kind: ToastKind.failed);
    if (drag.files.firstOrNull case final file?) _take(file);
  }

  Future<void> choose() async {
    final file = await ref.read(computerFilesProvider).choose(widget.kinds.endings);
    if (file != null && mounted) _take(file);
  }

  void _take(DeskFile file) {
    _drop();
    final w = context.words;
    final wrong = !widget.kinds.endings.contains(file.kind)
        ? w.fileWrongKind(widget.kinds.names)
        : file.size > FileBox.megabytes * 1024 * 1024
        ? w.fileTooLarge(FileBox.megabytes)
        : null;
    if (wrong == null) {
      unawaited(_send(file));
    } else {
      setState(() => _load = _Load(file, state: UploadState.failed, fault: wrong));
    }
  }

  /// Forgets the file, on its way or there.
  void _drop() {
    _turn++;
    if (_load?.state == UploadState.done) widget.onGone?.call();
    setState(() => _load = null);
  }

  Future<void> _send(DeskFile file) async {
    final turn = ++_turn;
    setState(() => _load = _Load(file));
    try {
      await for (final share in ref.read(fileDeskProvider).send(file)) {
        if (!mounted || turn != _turn) return;
        setState(() => _load = _Load(file, share: share));
      }
      if (!mounted || turn != _turn) return;
      await widget.onSent(file);
      if (mounted && turn == _turn) setState(() => _load = _Load(file, state: UploadState.done));
    } on Failure catch (e) {
      if (!mounted || turn != _turn) return;
      final fault = e is Offline ? context.words.fileOffline : context.words.fileFault;
      setState(() => _load = _Load(file, state: UploadState.failed, fault: fault, again: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, load = _load;
    if (load != null) {
      return EmdSlab(
        children: [
          EmdUpload(
            load.file.name,
            words: switch (load.state) {
              UploadState.going => w.fileSending((load.share * 100).round()),
              UploadState.done => w.fileAdded,
              UploadState.failed => load.fault,
            },
            state: load.state,
            share: load.share,
            obj: const {'jpg', 'jpeg', 'png'}.contains(load.file.kind) ? Obj.photo : Obj.pdf,
            retry: load.again ? w.tryAgain : null,
            onRetry: () => _send(load.file),
            stop: w.fileTakeOut(load.file.name),
            onStop: _drop,
          ),
        ],
      );
    }
    if (FileBox.drops(context, ref)) {
      return EmdDrop(
        widget.words,
        sub: w.fileKinds(widget.kinds.names, FileBox.megabytes),
        action: w.fileChoose,
        over: _over,
        onPressed: choose,
      );
    }
    return switch (widget.button) {
      final words? => EmdButton.secondary(words, icon: EmdIcons.fileEarmarkArrowUp, onPressed: choose),
      null => const SizedBox(),
    };
  }
}
