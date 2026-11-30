import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/backup/data/backup_file_picker.dart';
import 'package:pay_rent/features/backup/data/backup_service.dart';
import 'package:pay_rent/features/backup/domain/backup_manifest.dart';
import 'package:pay_rent/features/export/data/share_service.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Create a backup and share it, or restore one (FR-29).
class BackupScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  var _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_busy) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(l10n.backupCreateTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l10n.backupCreateBody, style: muted),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('backup.create'),
            onPressed: _busy ? null : _create,
            icon: const Icon(Symbols.archive_rounded),
            label: Text(l10n.backupCreate),
          ),
          const Divider(height: 48),
          Text(l10n.backupRestoreTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l10n.backupRestoreBody, style: muted),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('backup.restore'),
            onPressed: _busy ? null : _restore,
            icon: const Icon(Symbols.unarchive_rounded),
            label: Text(l10n.backupRestore),
          ),
        ],
      ),
    );
  }

  Future<void> _create() => _run<bool>(() async {
    final path = await ref.read(backupServiceProvider).create();
    await ref
        .read(shareServiceProvider)
        .shareFile(path, mimeType: 'application/zip', subject: 'Pay Rent');
    return true;
  });

  Future<void> _restore() async {
    final l10n = context.l10n;
    final service = ref.read(backupServiceProvider);
    final picked = await _run(() async {
      final path = await ref.read(backupFilePickerProvider).pick();
      if (path == null) return null;
      return (path: path, manifest: await service.inspect(path));
    });
    if (picked == null || !mounted) return;
    final manifest = picked.manifest;
    final contents = [
      l10n.backupCountProperties(manifest.properties),
      l10n.backupCountReadings(manifest.readings),
      l10n.backupCountPhotos(manifest.photos),
    ].join(', ');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Symbols.warning_rounded),
        title: Text(
          l10n.backupConfirmTitle(
            DateFormat.yMMMd(l10n.localeName)
                .add_Hm()
                .format(manifest.createdAt.toLocal()),
          ),
        ),
        content: Text(l10n.backupConfirmBody(contents)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('backup.confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.backupRestoreAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final restored = await _run(() async {
      await service.restore(picked.path);
      return true;
    });
    if (restored ?? false) _show(l10n.backupRestored);
  }

  /// Runs [action] with the progress bar on; shows errors and returns
  /// `null` when it fails.
  Future<T?> _run<T>(Future<T?> Function() action) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      return await action();
    } on BackupException catch (e) {
      _show(switch (e.error) {
        BackupError.notABackup => l10n.backupErrorNotABackup,
        BackupError.tooNew => l10n.backupErrorTooNew,
        BackupError.damaged => l10n.backupErrorDamaged,
      });
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      _show(l10n.backupFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    return null;
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
