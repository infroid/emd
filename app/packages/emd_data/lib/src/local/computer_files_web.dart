import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';

import 'computer_files.dart';

ComputerFiles? browserFiles() => _BrowserFiles();

class _BrowserFiles implements ComputerFiles {
  @override
  bool get takesDrops => true;
  @override
  late final Stream<FileDrag> drags = _listen();

  static Stream<FileDrag> _listen() {
    late final StreamController<FileDrag> out;

    // words and pictures of the page itself can be dragged too, and are not for us
    bool isFile(DragEvent e) => e.dataTransfer?.types.toDart.any((t) => t.toDart == 'Files') ?? false;

    void over(DragEvent e) {
      if (!isFile(e)) return;
      e.preventDefault();
      out.add(const FileDrag.over());
    }

    void leave(DragEvent e) {
      // null: out of the window, not from one part of the page to the next
      if (e.relatedTarget == null) out.add(const FileDrag.gone());
    }

    void drop(DragEvent e) {
      if (!isFile(e)) return;
      e.preventDefault();
      out.add(FileDrag.dropped(_read(e.dataTransfer?.files)));
    }

    final hear = {'dragover': over.toJS, 'dragleave': leave.toJS, 'drop': drop.toJS};
    return (out = StreamController.broadcast(
      onListen: () => hear.forEach((what, how) => document.addEventListener(what, how)),
      onCancel: () => hear.forEach((what, how) => document.removeEventListener(what, how)),
    )).stream;
  }

  static List<DeskFile> _read(FileList? files) => [
    for (var i = 0; i < (files?.length ?? 0); i++)
      if (files!.item(i) case final f?) DeskFile(f.name, f.size),
  ];

  @override
  Future<DeskFile?> choose(List<String> kinds) {
    final chosen = Completer<DeskFile?>();
    final input = HTMLInputElement()
      ..type = 'file'
      ..accept = [for (final k in kinds) '.$k'].join(',');
    input
      ..addEventListener('change', ((Event _) => chosen.complete(_read(input.files).firstOrNull)).toJS)
      ..addEventListener('cancel', ((Event _) => chosen.complete(null)).toJS)
      ..click();
    return chosen.future;
  }
}
