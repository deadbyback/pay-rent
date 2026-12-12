import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';
import 'package:pay_rent/features/export/data/message_options_store.dart';
import 'package:pay_rent/features/export/data/share_service.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/export/presentation/bill_image.dart';
import 'package:pay_rent/features/export/presentation/bill_message.dart';
import 'package:pay_rent/features/export/presentation/bill_pdf.dart';
import 'package:pay_rent/features/export/presentation/bill_texts.dart';
import 'package:pay_rent/features/export/presentation/export_providers.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/presentation/language_names.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/l10n/l10n.dart';

enum ExportFormat { pdf, image, text }

/// Width of the exported picture in pixels.
const double exportImageWidth = 1200;

/// Export preview: format, document language and photos, then the system
/// share sheet (FR-22 – FR-25).
class ExportScreen extends ConsumerStatefulWidget {
  const new({required this.periodKey, super.key});

  final String periodKey;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  final GlobalKey<State<StatefulWidget>> _preview = GlobalKey();
  ExportFormat _format = ExportFormat.pdf;
  var _photos = true;
  var _busy = false;

  /// What the text message leaves out, loaded per property on first use.
  BillMessageOptions? _messageOptions;

  BillMessageOptions _optionsFor(BillDocument doc) => _messageOptions ??= ref
      .read(messageOptionsStoreProvider)
      .optionsFor(doc.property.id);

  void _setOptions(BillDocument doc, BillMessageOptions options) {
    setState(() => _messageOptions = options);
    unawaited(
      ref.read(messageOptionsStoreProvider).save(doc.property.id, options),
    );
  }

  String _message(BillDocument doc, BillTexts texts) =>
      buildBillMessage(doc, texts, options: _optionsFor(doc));

  AppLanguage _language(BuildContext context) {
    final saved = ref.watch(exportLanguageControllerProvider);
    final hidden = ref.watch(languagePolicyProvider).hidden;
    // A hidden language gives way to the app language, as in the app.
    return saved != null && !hidden.contains(saved)
        ? saved
        : AppLanguage.fromCode(context.l10n.localeName) ?? AppLanguage.en;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final document = ref.watch(billDocumentProvider(widget.periodKey));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportTitle)),
      body: switch (document) {
        AsyncData(value: final doc?) => _body(context, doc),
        AsyncError() => EmptyState(
          icon: Symbols.error_rounded,
          title: l10n.errorGeneric,
        ),
        AsyncData() => EmptyState(
          icon: Symbols.receipt_long_rounded,
          title: l10n.errorGeneric,
        ),
        _ => const SizedBox.shrink(),
      },
      bottomNavigationBar: switch (document) {
        AsyncData(value: final doc?) when _format == ExportFormat.text =>
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    key: const Key('export.copy'),
                    onPressed: () => _copy(doc),
                    icon: const Icon(Symbols.content_copy_rounded),
                    label: Text(l10n.exportCopy),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      key: const Key('export.share'),
                      onPressed: () => _shareText(doc),
                      icon: const Icon(Symbols.send_rounded),
                      label: Text(l10n.exportShare),
                    ),
                  ),
                ],
              ),
            ),
          ),
        AsyncData(value: final doc?) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FilledButton.icon(
              key: const Key('export.share'),
              onPressed: _busy ? null : () => _share(doc),
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Symbols.share_rounded),
              label: Text(l10n.exportShare),
            ),
          ),
        ),
        _ => null,
      },
    );
  }

  Widget _body(BuildContext context, BillDocument doc) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final language = _language(context);
    final texts = BillTexts(lookupAppLocalizations(Locale(language.code)));
    final photoCount = doc.photos.length;
    // Not lazy: the preview must stay built to be captured.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<ExportFormat>(
            segments: [
              ButtonSegment(
                value: ExportFormat.pdf,
                label: Text(l10n.exportFormatPdf),
                icon: const Icon(Symbols.picture_as_pdf_rounded),
              ),
              ButtonSegment(
                value: ExportFormat.image,
                label: Text(l10n.exportFormatImage),
                icon: const Icon(Symbols.image_rounded),
              ),
              ButtonSegment(
                value: ExportFormat.text,
                label: Text(l10n.exportFormatText),
                icon: const Icon(Symbols.chat_rounded),
              ),
            ],
            selected: {_format},
            onSelectionChanged: (s) => setState(() => _format = s.single),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<AppLanguage>(
            key: const Key('export.language'),
            initialValue: language,
            decoration: InputDecoration(labelText: l10n.exportLanguage),
            items: [
              for (final value in ref.watch(languagePolicyProvider).visible)
                DropdownMenuItem(value: value, child: Text(value.nativeName)),
            ],
            onChanged: (value) {
              if (value != null) {
                unawaited(
                  ref
                      .read(exportLanguageControllerProvider.notifier)
                      .select(value),
                );
              }
            },
          ),
          if (_format == ExportFormat.text)
            ..._textOptions(context, doc, texts)
          else ...[
            SwitchListTile(
              key: const Key('export.photos'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.exportPhotos),
              subtitle: Text(l10n.exportPhotosCount(photoCount)),
              value: _photos && photoCount > 0,
              onChanged: photoCount == 0
                  ? null
                  : (on) => setState(() => _photos = on),
            ),
            Text(
              _format == ExportFormat.pdf
                  ? l10n.exportPdfHint
                  : l10n.exportImageHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: RepaintBoundary(
                  key: _preview,
                  child: BillImage(
                    key: const Key('export.preview'),
                    document: doc,
                    texts: texts,
                    createdAt: ref.read(clockProvider).now(),
                    photos: _photos,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// What goes into the message, and the message itself.
  List<Widget> _textOptions(
    BuildContext context,
    BillDocument doc,
    BillTexts texts,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final options = _optionsFor(doc);
    return [
      const SizedBox(height: 8),
      Text(
        l10n.exportTextHint,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      SwitchListTile(
        key: const Key('export.text.readings'),
        contentPadding: EdgeInsets.zero,
        title: Text(l10n.exportTextReadings),
        value: options.readings,
        onChanged: (on) => _setOptions(doc, options.copyWith(readings: on)),
      ),
      for (final line in doc.statement.lines)
        CheckboxListTile(
          key: Key('export.text.line.${line.chargeId}'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(line.title),
          secondary: Text(
            texts.lineTotal(line),
            style: theme.textTheme.bodyMedium,
          ),
          value: !options.hiddenCharges.contains(line.chargeId),
          onChanged: (on) => _setOptions(
            doc,
            options.copyWith(
              hiddenCharges: on ?? false
                  ? ({...options.hiddenCharges}..remove(line.chargeId))
                  : {...options.hiddenCharges, line.chargeId},
            ),
          ),
        ),
      const SizedBox(height: 12),
      DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SelectableText(
            _message(doc, texts),
            key: const Key('export.text.preview'),
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ),
    ];
  }

  BillTexts get _texts =>
      BillTexts(lookupAppLocalizations(Locale(_language(context).code)));

  Future<void> _copy(BillDocument doc) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = context.l10n.exportCopied;
    await Clipboard.setData(ClipboardData(text: _message(doc, _texts)));
    ref.read(designMetricsProvider).billShared('copy');
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  Future<void> _shareText(BillDocument doc) async {
    final texts = _texts;
    await ref
        .read(shareServiceProvider)
        .shareText(
          _message(doc, texts),
          subject: '${texts.l10n.docSubtitle} · ${texts.period(doc.statement)}',
        );
    ref.read(designMetricsProvider).billShared('text');
  }

  Future<void> _share(BillDocument doc) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final texts = BillTexts(
      lookupAppLocalizations(Locale(_language(context).code)),
    );
    setState(() => _busy = true);
    try {
      final period = doc.statement.period.key;
      final (name, mime, bytes) = switch (_format) {
        ExportFormat.pdf => (
          'bill-$period.pdf',
          'application/pdf',
          await buildBillPdf(
            doc,
            texts,
            fonts: await PdfFonts.load(),
            createdAt: ref.read(clockProvider).now(),
            photos: _photos,
          ),
        ),
        ExportFormat.image || ExportFormat.text => (
          'bill-$period.png',
          'image/png',
          await _capture(),
        ),
      };
      final path = await ref.read(exportFilesProvider).write(name, bytes);
      await ref
          .read(shareServiceProvider)
          .shareFile(
            path,
            mimeType: mime,
            subject:
                '${texts.l10n.docSubtitle} · ${texts.period(doc.statement)}',
          );
      ref.read(designMetricsProvider).billShared(_format.name);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The preview as a PNG [exportImageWidth] pixels wide.
  Future<Uint8List> _capture() async {
    final boundary =
        _preview.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: exportImageWidth / boundary.size.width,
    );
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }
}
