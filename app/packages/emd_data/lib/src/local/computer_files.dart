import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'computer_files_none.dart' if (dart.library.js_interop) 'computer_files_web.dart';
import 'phone_tools.dart';

/// A file on the computer of somebody at work. Only its name and its size are read: there is no server yet that could take what is in it.
@immutable
class DeskFile {
  const DeskFile(this.name, this.size);
  final String name;

  /// In bytes.
  final int size;

  /// The ending, in small letters: `pdf`. Empty when there is none.
  String get kind => name.contains('.') ? name.split('.').last.toLowerCase() : '';
}

/// What a mouse does with files above the window.
enum DragStep { over, gone, dropped }

@immutable
class FileDrag {
  const FileDrag.over() : step = DragStep.over, files = const [];
  const FileDrag.gone() : step = DragStep.gone, files = const [];
  const FileDrag.dropped(this.files) : step = DragStep.dropped;
  final DragStep step;
  final List<DeskFile> files;
}

/// Where somebody at work takes a file from: the window of the browser, or the files of the phone.
abstract interface class ComputerFiles {
  /// Files can be let go here. Without it a page shows only its button.
  bool get takesDrops;

  /// While somebody listens, a file that is let go anywhere on the window comes here. Otherwise the browser would open it and the page, with
  /// all that was typed, would be gone.
  Stream<FileDrag> get drags;

  /// Null when the person changed their mind. [kinds] are endings: `pdf`, `jpg`.
  Future<DeskFile?> choose(List<String> kinds);
}

/// Without a browser: nothing can be dropped, and [PhoneTools] asks for the file.
class PhoneFiles implements ComputerFiles {
  const PhoneFiles(this.phone);
  final PhoneTools phone;

  @override
  bool get takesDrops => false;
  @override
  Stream<FileDrag> get drags => const Stream.empty();
  @override
  Future<DeskFile?> choose(List<String> kinds) async {
    final file = await phone.chooseFile(kinds: kinds);
    return file == null ? null : DeskFile(file.name, file.bytes.length);
  }
}

final computerFilesProvider = Provider<ComputerFiles>(
  (ref) => browserFiles() ?? PhoneFiles(ref.watch(phoneToolsProvider)),
);
