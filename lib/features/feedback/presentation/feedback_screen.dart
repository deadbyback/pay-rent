import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/feedback/domain/feedback.dart';
import 'package:pay_rent/features/feedback/presentation/feedback_providers.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// A bug report or idea from a tester, optionally with a photo.
class FeedbackScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _message = TextEditingController();
  final _contact = TextEditingController();
  String? _photoPath;
  var _sending = false;

  @override
  void dispose() {
    _message.dispose();
    _contact.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final reporter = ref.watch(crashReporterProvider);
    final photoPath = _photoPath;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_sending) const LinearProgressIndicator(),
          Text(l10n.feedbackIntro, style: muted),
          const SizedBox(height: 16),
          TextField(
            key: const Key('feedback.message'),
            controller: _message,
            minLines: 5,
            maxLines: 12,
            maxLength: 4000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.feedbackMessage,
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('feedback.contact'),
            controller: _contact,
            decoration: InputDecoration(
              labelText: l10n.feedbackContact,
              hintText: l10n.feedbackContactHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          if (photoPath == null)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const Key('feedback.photo.camera'),
                  onPressed: () => _pickPhoto(PhotoSource.camera),
                  icon: const Icon(Symbols.photo_camera_rounded),
                  label: Text(l10n.readingPhotoTake),
                ),
                OutlinedButton.icon(
                  key: const Key('feedback.photo.gallery'),
                  onPressed: () => _pickPhoto(PhotoSource.gallery),
                  icon: const Icon(Symbols.photo_library_rounded),
                  label: Text(l10n.readingPhotoPick),
                ),
              ],
            )
          else
            Row(
              key: const Key('feedback.photo.attached'),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: Image.file(
                      File(photoPath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const Icon(Symbols.broken_image_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                TextButton.icon(
                  key: const Key('feedback.photo.remove'),
                  onPressed: () => setState(() => _photoPath = null),
                  icon: const Icon(Symbols.close_rounded),
                  label: Text(l10n.readingPhotoRemove),
                ),
              ],
            ),
          const SizedBox(height: 24),
          Text(
            reporter.running
                ? l10n.feedbackSentWith
                : reporter.configured
                ? l10n.feedbackShareInstead
                : l10n.feedbackShareNoDirect,
            style: muted,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('feedback.send'),
            onPressed: _sending || _message.text.trim().isEmpty ? null : _send,
            icon: const Icon(Symbols.send_rounded),
            label: Text(l10n.feedbackSend),
          ),
        ],
      ),
    );
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    final path = await ref.read(photoPickerProvider).pick(source);
    if (path != null && mounted) setState(() => _photoPath = path);
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final contact = _contact.text.trim();
    setState(() => _sending = true);
    try {
      final delivery = await ref
          .read(feedbackSenderProvider)
          .send(
            FeedbackDraft(
              message: _message.text.trim(),
              contact: contact.isEmpty ? null : contact,
              photoPath: _photoPath,
            ),
          );
      if (delivery == FeedbackDelivery.sent) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.feedbackSent)));
      }
      navigator.pop();
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.feedbackFailed)));
      if (mounted) setState(() => _sending = false);
    }
  }
}
