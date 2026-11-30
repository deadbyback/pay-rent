import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/suppliers/data/drift_submission_repository.dart';
import 'package:pay_rent/features/suppliers/domain/submission.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';
import 'package:pay_rent/features/suppliers/presentation/supplier_labels.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Records that [reading] was sent, with an optional request number and
/// a screenshot of the supplier's reply as proof. `true` once saved.
Future<bool?> showMarkSubmittedSheet(
  BuildContext context, {
  required Reading reading,
  ChannelKind? channel,
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => _MarkSubmittedSheet(reading: reading, channel: channel),
);

class _MarkSubmittedSheet extends ConsumerStatefulWidget {
  const new({required this.reading, this.channel});

  final Reading reading;
  final ChannelKind? channel;

  @override
  ConsumerState<_MarkSubmittedSheet> createState() =>
      _MarkSubmittedSheetState();
}

class _MarkSubmittedSheetState extends ConsumerState<_MarkSubmittedSheet> {
  final _confirmation = TextEditingController();
  late ChannelKind? _channel = widget.channel;
  String? _screenshot;
  bool _saving = false;

  @override
  void dispose() {
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    final path = await ref.read(photoPickerProvider).pick(PhotoSource.gallery);
    if (path != null && mounted) setState(() => _screenshot = path);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final now = ref.read(clockProvider).now();
    try {
      final photo = _screenshot == null
          ? null
          : await ref
                .read(photoRepositoryProvider)
                .import(_screenshot!, takenAt: now);
      final confirmation = _confirmation.text.trim();
      await ref
          .read(submissionRepositoryProvider)
          .create(
            SubmissionDraft(
              meterId: widget.reading.meterId,
              readingId: widget.reading.id,
              submittedAt: now,
              channel: _channel,
              confirmation: confirmation.isEmpty ? null : confirmation,
              photoId: photo?.id,
            ),
          );
      if (mounted) Navigator.of(context).pop(true);
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          children: [
            Text(l10n.supplierMarkTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              l10n.supplierMarkHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ChannelKind?>(
              key: const Key('mark.channel'),
              initialValue: _channel,
              decoration: InputDecoration(labelText: l10n.supplierMarkChannel),
              items: [
                DropdownMenuItem(child: Text(l10n.supplierMarkChannelNone)),
                for (final kind in ChannelKind.values)
                  DropdownMenuItem(
                    value: kind,
                    child: Text(l10n.channelName(kind)),
                  ),
              ],
              onChanged: (kind) => setState(() => _channel = kind),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('mark.confirmation'),
              controller: _confirmation,
              maxLength: 200,
              decoration: InputDecoration(
                labelText: l10n.supplierMarkConfirmation,
                helperText: l10n.optional,
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            if (_screenshot case final path?)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(path),
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Symbols.image_rounded),
                  ),
                ),
                title: Text(l10n.supplierMarkScreenshotAdded),
                trailing: IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Symbols.close_rounded),
                  onPressed: () => setState(() => _screenshot = null),
                ),
              )
            else
              OutlinedButton.icon(
                key: const Key('mark.screenshot'),
                onPressed: _saving ? null : _pickScreenshot,
                icon: const Icon(Symbols.add_photo_alternate_rounded),
                label: Text(l10n.supplierMarkScreenshot),
              ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('mark.save'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.supplierMarkSave),
            ),
          ],
        ),
      ),
    );
  }
}
