import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'share_service.g.dart';

/// Hands a file to the system share sheet (FR-24).
abstract interface class ShareService {
  Future<void> shareFile(
    String path, {
    required String mimeType,
    String? subject,
  });

  /// Shares plain text, such as a bill message for a messenger.
  Future<void> shareText(String text, {String? subject});
}

class SystemShareService implements ShareService {
  const new();

  @override
  Future<void> shareFile(
    String path, {
    required String mimeType,
    String? subject,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: mimeType)],
        subject: subject,
      ),
    );
  }

  @override
  Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}

/// Writes exported files into a temporary folder, replacing the previous
/// export of the same name.
class ExportFiles {
  new(this._directory);

  final Future<Directory> Function() _directory;

  Future<String> write(String name, Uint8List bytes) async {
    final directory = await _directory();
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}

@Riverpod(keepAlive: true)
ShareService shareService(Ref ref) => const SystemShareService();

@Riverpod(keepAlive: true)
ExportFiles exportFiles(Ref ref) => ExportFiles(
  () async =>
      Directory(p.join((await getTemporaryDirectory()).path, 'exports')),
);
