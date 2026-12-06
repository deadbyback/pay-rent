import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/backup/data/backup_file_picker.dart';
import 'package:pay_rent/features/backup/data/backup_service.dart';
import 'package:pay_rent/features/backup/domain/backup_manifest.dart';
import 'package:pay_rent/features/export/data/share_service.dart';
import 'package:pay_rent/features/export/domain/csv_export.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:pay_rent/features/ocr/data/sample_uploader.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Create a backup and share it, or restore one (FR-29).
class BackupScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  var _busy = false;
  int? _sampleCount;

  @override
  void initState() {
    super.initState();
    unawaited(_countSamples());
  }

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
          const Divider(height: 48),
          Text(l10n.csvTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l10n.csvBody, style: muted),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('csv.export'),
            onPressed: _busy ? null : _exportCsv,
            icon: const Icon(Symbols.table_view_rounded),
            label: Text(l10n.csvExport),
          ),
          const Divider(height: 48),
          Text(l10n.samplesTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l10n.samplesBody, style: muted),
          SwitchListTile(
            key: const Key('samples.keep'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.samplesKeep),
            value: _samples.consent == SampleConsent.granted,
            onChanged: _busy
                ? null
                : (on) async {
                    final wasSending = _samples.uploads;
                    await _samples.setConsent(granted: on, upload: false);
                    if (!on && wasSending) await _uploader.revoke();
                    setState(() {});
                  },
          ),
          if (_uploader.available)
            SwitchListTile(
              key: const Key('samples.upload'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.samplesUpload),
              subtitle: Text(l10n.samplesUploadBody),
              value: _samples.uploads,
              onChanged: _busy || _samples.consent != SampleConsent.granted
                  ? null
                  : (on) async {
                      await _uploader.setEnabled(on: on);
                      setState(() {});
                    },
            ),
          Text(
            l10n.samplesCount(_sampleCount ?? 0),
            key: const Key('samples.count'),
            style: muted,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const Key('samples.share'),
                onPressed: _busy || (_sampleCount ?? 0) == 0
                    ? null
                    : _shareSamples,
                icon: const Icon(Symbols.share_rounded),
                label: Text(l10n.samplesShare),
              ),
              TextButton.icon(
                key: const Key('samples.delete'),
                onPressed: _busy || (_sampleCount ?? 0) == 0
                    ? null
                    : _deleteSamples,
                icon: const Icon(Symbols.delete_rounded),
                label: Text(l10n.samplesDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }

  RecognitionSamples get _samples => ref.read(recognitionSamplesProvider);
  SampleUploader get _uploader => ref.read(sampleUploaderProvider);

  /// Readings, bill lines and payments of the current property as CSV
  /// tables in one zip, for a spreadsheet.
  Future<void> _exportCsv() => _run<bool>(() async {
    final meters = await ref.read(allMetersProvider.future);
    final readings = await ref.read(propertyReadingsProvider.future);
    final periods = await ref.read(billingPeriodsProvider.future);
    final statements = [
      for (final period in periods.reversed)
        if (await ref.read(statementProvider(period.key).future) case final s?
            when s.lines.isNotEmpty)
          s,
    ];
    final day = ref
        .read(clockProvider)
        .now()
        .toLocal()
        .toIso8601String()
        .substring(0, 10);
    final path = await ref.read(backupServiceProvider).zipTexts(
      'tables-$day.zip',
      {
        'readings.csv': CsvExport.readings(meters, readings),
        'bills.csv': CsvExport.billLines(statements),
        'payments.csv': CsvExport.payments(statements),
      },
    );
    await ref
        .read(shareServiceProvider)
        .shareFile(path, mimeType: 'application/zip');
    return true;
  });

  Future<void> _countSamples() async {
    final count = await _samples.count();
    if (mounted) setState(() => _sampleCount = count);
  }

  Future<void> _shareSamples() => _run<bool>(() async {
    final path = await ref
        .read(backupServiceProvider)
        .scratchFile('pay-rent-samples.zip');
    await _samples.export(path);
    await ref
        .read(shareServiceProvider)
        .shareFile(path, mimeType: 'application/zip', subject: 'PayRent');
    return true;
  });

  Future<void> _deleteSamples() async {
    final l10n = context.l10n;
    final done = await _run<bool>(() async {
      await _samples.clear();
      // Deleting here deletes what was sent, too.
      await _uploader.revoke();
      return true;
    });
    await _countSamples();
    if (done ?? false) _show(l10n.samplesDeleted);
  }

  Future<void> _create() => _run<bool>(() async {
    final path = await ref.read(backupServiceProvider).create();
    await ref
        .read(shareServiceProvider)
        .shareFile(path, mimeType: 'application/zip', subject: 'PayRent');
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
