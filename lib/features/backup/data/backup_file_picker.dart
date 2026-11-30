import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_file_picker.g.dart';

/// Lets the user choose a backup file.
abstract interface class BackupFilePicker {
  /// A local copy of the chosen file, or `null` when cancelled.
  Future<String?> pick();
}

class SystemBackupFilePicker implements BackupFilePicker {
  const new();

  @override
  Future<String?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    if (file == null) return null;
    if (file.path case final path?) return path;
    // A content:// file from another app: copy it to read it.
    final dir = Directory(
      p.join((await getTemporaryDirectory()).path, 'backup-picked'),
    );
    await dir.create(recursive: true);
    final copy = File(p.join(dir.path, 'backup.zip'));
    final sink = copy.openWrite();
    try {
      await sink.addStream(file.readAsByteStream());
    } finally {
      await sink.close();
    }
    return copy.path;
  }
}

@Riverpod(keepAlive: true)
BackupFilePicker backupFilePicker(Ref ref) => const SystemBackupFilePicker();
