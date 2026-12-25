import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where the app document is kept.
abstract interface class Storage {
  Future<String?> read();
  Future<void> write(String content);

  /// Keeps an unreadable document aside so it is not overwritten.
  Future<void> quarantine();
}

/// One JSON file in the app's private documents folder.
class FileStorage implements Storage {
  Future<void> _last = Future.value();

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/gardenplan.json');
  }

  @override
  Future<String?> read() async {
    final file = await _file();
    return await file.exists() ? file.readAsString() : null;
  }

  /// Writes run one after another, and each replaces the file in one step, so
  /// a crash leaves either the old or the new document.
  @override
  Future<void> write(String content) {
    final next = _last.then((_) async {
      final file = await _file();
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(content, flush: true);
      await temp.rename(file.path);
    });
    _last = next.catchError((Object _) {});
    return next;
  }

  @override
  Future<void> quarantine() async {
    final file = await _file();
    if (await file.exists()) {
      await file.rename(
        '${file.path}.bad-${DateTime.now().millisecondsSinceEpoch}',
      );
    }
  }
}
