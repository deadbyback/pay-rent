import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/features/suppliers/data/drift_submission_repository.dart';
import 'package:pay_rent/features/suppliers/data/supplier_catalog.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission.dart';
import 'package:pay_rent/features/suppliers/domain/submission_rules.dart';
import 'package:pay_rent/features/suppliers/presentation/supplier_labels.dart';
import 'package:pay_rent/features/suppliers/presentation/suppliers_providers.dart';
import 'package:pay_rent/features/suppliers/presentation/widgets/mark_submitted_sheet.dart';
import 'package:pay_rent/features/suppliers/presentation/widgets/submit_sheet.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Sending readings to the meter's supplier: set it up, send the latest
/// reading in a tap, and keep proof that it was sent (FR-31–FR-33).
class SupplierCard extends ConsumerWidget {
  const new({required this.meter, super.key});

  final Meter meter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supplier = meter.supplier;
    if (supplier == null) {
      return meter.isReplaced ? const SizedBox.shrink() : _SetUp(meter);
    }
    final catalog = ref.watch(supplierCatalogProvider).value;
    final status = ref.watch(submissionStatusProvider(meter.id)).value;
    if (catalog == null || status == null) return const SizedBox.shrink();
    return _Configured(
      meter: meter,
      supplier: supplier,
      catalog: catalog,
      status: status,
    );
  }
}

class _SetUp extends StatelessWidget {
  const new(this.meter);

  final Meter meter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Symbols.send_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.supplierSetUpTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.supplierSetUpBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const Key('supplier.setUp'),
                onPressed: () =>
                    context.push(AppRoutes.meterSupplier(meter.id)),
                child: Text(l10n.supplierSetUp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Configured extends ConsumerWidget {
  const new({
    required this.meter,
    required this.supplier,
    required this.catalog,
    required this.status,
  });

  final Meter meter;
  final MeterSupplier supplier;
  final SupplierCatalog catalog;
  final SubmissionStatus status;

  Future<void> _send(BuildContext context, String name) async {
    final reading = status.reading!;
    final channel = await showSubmitSheet(
      context,
      meter: meter,
      reading: reading,
      supplierName: name,
      channels: supplier.channels(catalog.byId(supplier.supplierId)),
    );
    if (channel == null || !context.mounted) return;
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 10),
          content: Text(l10n.supplierSentQuestion),
          action: SnackBarAction(
            label: l10n.supplierMark,
            onPressed: () => unawaited(
              showMarkSubmittedSheet(
                context,
                reading: reading,
                channel: channel,
              ),
            ),
          ),
        ),
      );
  }

  Future<void> _unmark(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.supplierUnmarkTitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('supplier.unmark.confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.supplierUnmark),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(submissionRepositoryProvider).delete(status.submission!.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dates = DateFormat.MMMd(l10n.localeName);
    final name = supplierName(supplier, catalog, l10n.localeName);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final submission = status.submission;
    final canSend = !meter.isReplaced && status.reading != null;

    final statusText = switch (status.state) {
      SubmissionState.noReading => l10n.supplierStatusNoReading,
      SubmissionState.due => l10n.supplierStatusDue(
        dates.format(status.windowEnd),
      ),
      SubmissionState.notSent => l10n.supplierStatusNotSent(
        dates.format(status.windowStart),
      ),
      SubmissionState.sent => l10n.supplierStatusSent(
        dates.format(submission!.submittedAt.toLocal()),
      ),
    };
    final statusColor = switch (status.state) {
      SubmissionState.due => theme.colorScheme.error,
      SubmissionState.sent => theme.colorScheme.primary,
      _ => theme.colorScheme.onSurfaceVariant,
    };

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Symbols.send_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        key: const Key('supplier.name'),
                        style: theme.textTheme.titleMedium,
                      ),
                      if (supplier.account case final account?)
                        Text(l10n.supplierAccountShort(account), style: muted),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('supplier.edit'),
                  tooltip: l10n.supplierEdit,
                  onPressed: () =>
                      context.push(AppRoutes.meterSupplier(meter.id)),
                  icon: const Icon(Symbols.edit_rounded),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 36, right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.supplierWindowText(supplier.window), style: muted),
                  const SizedBox(height: 8),
                  Text(
                    statusText,
                    key: const Key('supplier.status'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: statusColor,
                    ),
                  ),
                  if (submission != null) _Proof(submission),
                ],
              ),
            ),
            if (canSend)
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  if (submission == null)
                    TextButton(
                      key: const Key('supplier.mark'),
                      onPressed: () => unawaited(
                        showMarkSubmittedSheet(
                          context,
                          reading: status.reading!,
                        ),
                      ),
                      child: Text(l10n.supplierMark),
                    )
                  else
                    TextButton(
                      key: const Key('supplier.unmark'),
                      onPressed: () => unawaited(_unmark(context, ref)),
                      child: Text(l10n.supplierUnmark),
                    ),
                  if (submission == null)
                    FilledButton.icon(
                      key: const Key('supplier.send'),
                      onPressed: () => unawaited(_send(context, name)),
                      icon: const Icon(Symbols.send_rounded),
                      label: Text(l10n.supplierSend),
                    )
                  else
                    OutlinedButton.icon(
                      key: const Key('supplier.send'),
                      onPressed: () => unawaited(_send(context, name)),
                      icon: const Icon(Symbols.send_rounded),
                      label: Text(l10n.supplierSendAgain),
                    ),
                ],
              )
            else
              const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// The request number and screenshot kept with a submission.
class _Proof extends ConsumerWidget {
  const new(this.submission);

  final Submission submission;

  Future<void> _showScreenshot(BuildContext context, String path) =>
      showDialog<void>(
        context: context,
        builder: (context) => Dialog(
          clipBehavior: Clip.antiAlias,
          child: InteractiveViewer(child: Image.file(File(path))),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final path = switch (submission.photoId) {
      final id? => ref.watch(photoPathProvider(id)).value,
      null => null,
    };
    final details = [
      if (submission.channel case final channel?) l10n.channelName(channel),
      ?submission.confirmation,
    ].join(' · ');
    if (details.isEmpty && path == null) return const SizedBox.shrink();
    return Row(
      children: [
        Expanded(
          child: Text(
            details,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (path != null)
          IconButton(
            key: const Key('supplier.screenshot'),
            tooltip: l10n.supplierScreenshot,
            onPressed: () => unawaited(_showScreenshot(context, path)),
            icon: const Icon(Symbols.image_rounded),
          ),
      ],
    );
  }
}
