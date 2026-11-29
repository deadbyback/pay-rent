import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/date_form_field.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/readings/presentation/reading_labels.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Adds a reading to [meterId], or edits [readingId].
class ReadingFormScreen extends ConsumerWidget {
  const new({required this.meterId, this.readingId, super.key});

  final String meterId;
  final String? readingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meter = ref.watch(meterProvider(meterId));
    final readings = ref.watch(meterReadingsProvider(meterId));
    return switch ((meter, readings)) {
      (AsyncData(value: final m?), AsyncData(value: final list)) =>
        _ReadingEditor(
          // A different reading needs fresh form state.
          key: ValueKey(readingId),
          meter: m,
          readings: list,
          reading: list.where((r) => r.id == readingId).firstOrNull,
        ),
      (AsyncError(), _) || (_, AsyncError()) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.errorGeneric)),
      ),
      _ => const Scaffold(body: SizedBox.shrink()),
    };
  }
}

class _ReadingEditor extends ConsumerStatefulWidget {
  const new({
    required this.meter,
    required this.readings,
    this.reading,
    super.key,
  });

  final Meter meter;

  /// Every reading of the meter, including [reading].
  final List<Reading> readings;
  final Reading? reading;

  @override
  ConsumerState<_ReadingEditor> createState() => _ReadingEditorState();
}

class _ReadingEditorState extends ConsumerState<_ReadingEditor> {
  late final DateTime _today = ref.read(clockProvider).now().toCalendarDate();
  late DateTime _takenAt = widget.reading?.takenAt ?? _today;
  late final _value = TextEditingController(
    text: widget.reading?.value.toString() ?? '',
  );
  late final _night = TextEditingController(
    text: widget.reading?.valueNight?.toString() ?? '',
  );
  late final _note = TextEditingController(text: widget.reading?.note);

  /// The saved photo, until the user removes or replaces it.
  late String? _photoId = widget.reading?.photoId;

  /// A picked picture not saved yet.
  String? _pendingPhoto;

  /// Errors show only after the first save attempt.
  var _submitted = false;
  var _saving = false;

  bool get _isNew => widget.reading == null;

  List<Reading> get _others => [
    for (final r in widget.readings)
      if (r.id != widget.reading?.id) r,
  ];

  ReadingCheck get _check => checkReading(
    meter: widget.meter,
    others: _others,
    takenAt: _takenAt,
    today: _today,
    value: parseDecimalInput(_value.text),
    valueNight: parseDecimalInput(_night.text),
  );

  @override
  void dispose() {
    _value.dispose();
    _night.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    final path = await ref.read(photoPickerProvider).pick(source);
    if (path != null && mounted) setState(() => _pendingPhoto = path);
  }

  void _removePhoto() => setState(() {
    _pendingPhoto = null;
    _photoId = null;
  });

  Future<void> _save() async {
    final check = _check;
    setState(() => _submitted = true);
    if (_saving || !check.isValid) return;
    setState(() => _saving = true);

    final value = parseDecimalInput(_value.text)!;
    final night = check.needsNight ? parseDecimalInput(_night.text) : null;
    final noteText = _note.text.trim();
    final note = noteText.isEmpty ? null : noteText;
    final readings = ref.read(readingRepositoryProvider);
    try {
      await ref.read(transactionRunnerProvider).run(() async {
        var photoId = _photoId;
        if (_pendingPhoto case final path?) {
          final photo = await ref
              .read(photoRepositoryProvider)
              .import(path, takenAt: ref.read(clockProvider).now());
          photoId = photo.id;
        }
        if (widget.reading case final reading?) {
          await readings.update(
            reading.copyWith(
              takenAt: _takenAt,
              value: value,
              valueNight: night,
              photoId: photoId,
              note: note,
            ),
          );
        } else {
          await readings.create(
            ReadingDraft(
              meterId: widget.meter.id,
              takenAt: _takenAt,
              value: value,
              valueNight: night,
              photoId: photoId,
              note: note,
            ),
          );
        }
      });
      if (mounted) context.pop();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveFailed)));
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.readingDeleteTitle),
        content: Text(l10n.readingDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('reading.delete.confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(readingRepositoryProvider).delete(widget.reading!.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final meter = widget.meter;
    final check = _check;
    final unit = l10n.unitLabel(meter.unit);
    final locale = l10n.localeName;
    final previous = check.previous;

    String? valueError(ReadingValueError? error, {required bool night}) {
      if (!_submitted || error == null) return null;
      final compared = switch (error) {
        ReadingValueError.belowPrevious =>
          night ? previous.valueNight : previous.value,
        ReadingValueError.aboveNext =>
          night ? check.next?.valueNight : check.next?.value,
        _ => null,
      };
      return l10n.readingValueErrorMessage(error, meter, compared: compared);
    }

    final previousText = [
      formatDecimal(previous.value, locale),
      if (check.needsNight && previous.valueNight != null)
        formatDecimal(previous.valueNight!, locale),
    ].join(' / ');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.meterTypeName(meter.type)),
        actions: [
          if (!_isNew)
            IconButton(
              key: const Key('reading.delete'),
              tooltip: l10n.delete,
              onPressed: _saving ? null : _delete,
              icon: const Icon(Symbols.delete_rounded),
            ),
          TextButton(
            key: const Key('reading.save'),
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: theme.colorScheme.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      UtilityIcon(meter.type),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerEnd,
                          child: MeterDrum(
                            value:
                                parseDecimalInput(_value.text) ?? Decimal.zero,
                            digits: meter.digits,
                            fractionDigits: meter.fractionDigits,
                            size: MeterDrumSize.lg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    key: const Key('reading.previous'),
                    l10n.readingPrevious(
                      '$previousText $unit',
                      DateFormat.yMMMd(locale).format(previous.takenAt),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (check.usage case final usage?)
                    Text(
                      key: const Key('reading.usage'),
                      l10n.readingUsage(l10n.usageWithUnit(usage, meter.unit)),
                      style: theme.textTheme.titleMedium,
                    ),
                ],
              ),
            ),
          ),
          if (check.isAnomaly) ...[
            const SizedBox(height: 12),
            _AnomalyBanner(text: l10n.readingAnomaly(anomalyFactor)),
          ],
          const SizedBox(height: 24),
          TextFormField(
            key: const Key('reading.value'),
            controller: _value,
            autofocus: _isNew,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [decimalInputFormatter],
            decoration: InputDecoration(
              labelText: check.needsNight
                  ? l10n.readingValueDay
                  : l10n.readingValue,
              suffixText: unit,
              errorText: valueError(check.valueError, night: false),
              errorMaxLines: 2,
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (check.needsNight) ...[
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('reading.night'),
              controller: _night,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [decimalInputFormatter],
              decoration: InputDecoration(
                labelText: l10n.readingValueNight,
                suffixText: unit,
                errorText: valueError(check.nightError, night: true),
                errorMaxLines: 2,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: 16),
          DateFormField(
            key: const Key('reading.date'),
            label: l10n.readingDate,
            value: _takenAt,
            firstDate: meter.installedAt,
            lastDate: _today,
            errorText: _submitted && check.dateError != null
                ? l10n.readingDateErrorMessage(check.dateError!)
                : null,
            onChanged: (date) => setState(() => _takenAt = date),
          ),
          const SizedBox(height: 24),
          Text(l10n.readingPhoto, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          _PhotoSection(
            pendingPath: _pendingPhoto,
            photoId: _photoId,
            onPick: _pickPhoto,
            onRemove: _removePhoto,
          ),
          const SizedBox(height: 24),
          TextFormField(
            key: const Key('reading.note'),
            controller: _note,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.readingNote,
              helperText: l10n.optional,
              counterText: '',
            ),
          ),
        ],
      ),
    );
  }
}

class _AnomalyBanner extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('reading.anomaly'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Symbols.warning_rounded, color: scheme.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
          ),
        ],
      ),
    );
  }
}

/// The attached photo with a remove button, or buttons to attach one.
class _PhotoSection extends ConsumerWidget {
  const new({
    required this.pendingPath,
    required this.photoId,
    required this.onPick,
    required this.onRemove,
  });

  final String? pendingPath;
  final String? photoId;
  final ValueChanged<PhotoSource> onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final path =
        pendingPath ??
        switch (photoId) {
          null => null,
          final id => ref.watch(photoPathProvider(id)).value,
        };
    if (pendingPath == null && photoId == null) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            key: const Key('reading.photo.camera'),
            onPressed: () => onPick(PhotoSource.camera),
            icon: const Icon(Symbols.photo_camera_rounded),
            label: Text(l10n.readingPhotoTake),
          ),
          OutlinedButton.icon(
            key: const Key('reading.photo.gallery'),
            onPressed: () => onPick(PhotoSource.gallery),
            icon: const Icon(Symbols.photo_library_rounded),
            label: Text(l10n.readingPhotoPick),
          ),
        ],
      );
    }
    return Row(
      key: const Key('reading.photo.attached'),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 96,
            height: 96,
            child: path == null
                ? const ColoredBox(color: Colors.black12)
                : Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Symbols.broken_image_rounded),
                  ),
          ),
        ),
        const SizedBox(width: 16),
        TextButton.icon(
          key: const Key('reading.photo.remove'),
          onPressed: onRemove,
          icon: const Icon(Symbols.close_rounded),
          label: Text(l10n.readingPhotoRemove),
        ),
      ],
    );
  }
}
