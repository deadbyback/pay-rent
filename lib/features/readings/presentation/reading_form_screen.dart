import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart' show HapticFeedback;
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
import 'package:pay_rent/core/widgets/photo_viewer.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:pay_rent/features/ocr/data/scan_frame_store.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/features/ocr/presentation/scan_screen.dart';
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
  const new({
    required this.meterId,
    this.readingId,
    this.scan = false,
    super.key,
  });

  final String meterId;
  final String? readingId;

  /// Opens the camera as soon as the form shows.
  final bool scan;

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
          scanFirst: scan,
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
    this.scanFirst = false,
    super.key,
  });

  final bool scanFirst;

  final Meter meter;

  /// Every reading of the meter, including [reading].
  final List<Reading> readings;
  final Reading? reading;

  @override
  ConsumerState<_ReadingEditor> createState() => _ReadingEditorState();
}

class _ReadingEditorState extends ConsumerState<_ReadingEditor> {
  @override
  void initState() {
    super.initState();
    if (widget.scanFirst) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_scan(night: false));
      });
    }
  }

  late final DateTime _today = ref.read(clockProvider).now().toCalendarDate();
  late DateTime _takenAt = widget.reading?.takenAt ?? _today;
  late final _value = TextEditingController(
    text: widget.reading?.value.toString() ?? '',
  );
  late final _night = TextEditingController(
    text: widget.reading?.valueNight?.toString() ?? '',
  );
  late final _note = TextEditingController(text: widget.reading?.note);
  final _valueFocus = FocusNode();
  final _nightFocus = FocusNode();

  /// The saved photo, until the user removes or replaces it.
  late String? _photoId = widget.reading?.photoId;

  /// A picked picture not saved yet.
  String? _pendingPhoto;

  /// Recognized values offered for each zone (FR-12).
  var _candidates = const <ReadingCandidate>[];
  var _nightCandidates = const <ReadingCandidate>[];

  /// The text a recognized value put in each field; editing it afterwards
  /// makes the reading "recognized, then corrected" (FR-13).
  String? _ocrText;
  String? _ocrNightText;

  /// Which zone is being recognized; `null` when idle.
  bool? _recognizingNight;

  /// A recognition ran for the zone and found nothing usable.
  var _ocrMissed = false;
  var _ocrNightMissed = false;

  /// The camera shots behind each zone's value, kept as recognition
  /// samples if the user agrees.
  ScanCapture? _dayScan;
  ScanCapture? _nightScan;

  /// Only the whole part was recognized; the user types the fraction.
  var _ocrPartial = false;
  var _ocrNightPartial = false;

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
    _valueFocus.dispose();
    _nightFocus.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    final path = await ref.read(photoPickerProvider).pick(source);
    if (path == null || !mounted) return;
    setState(() => _pendingPhoto = path);
    // A photo of an empty reading: try to read the digits from it.
    if (_value.text.trim().isEmpty) await _recognize(path, night: false);
  }

  Future<void> _scan({required bool night}) async {
    final frames = ref.read(scanFrameStoreProvider);
    final capture = await ref
        .read(meterCameraProvider)
        .capture(context, frame: frames.frameFor(widget.meter.id));
    if (capture == null || !mounted) return;
    // Next month the frame is already where this meter needs it.
    if (capture.frame case final frame?) {
      unawaited(frames.save(widget.meter.id, frame.fraction));
    }
    setState(() {
      _pendingPhoto = capture.photoPath;
      if (night) {
        _nightScan = capture;
      } else {
        _dayScan = capture;
      }
    });
    await _recognize(capture.originalPath, night: night, frame: capture.frame);
  }

  /// Consumption expected since the previous reading, from the meter's
  /// recent average.
  Decimal? _expectedUsage(ReadingCheck check, {required bool night}) {
    final history = usageHistory(widget.meter, _others).reversed.take(6);
    final rates = [
      for (final h in history)
        if (night ? h.usageNight : h.usage case final u?) u.toDouble() / h.days,
    ];
    if (rates.isEmpty) return null;
    final average = rates.reduce((a, b) => a + b) / rates.length;
    final days = _takenAt.difference(check.previous.takenAt).inDays;
    return Decimal.parse((average * (days < 1 ? 1 : days)).toStringAsFixed(3));
  }

  Future<void> _recognize(
    String path, {
    required bool night,
    ViewFrame? frame,
  }) async {
    setState(() => _recognizingNight = night);
    List<OcrResult> results;
    try {
      results = await ref
          .read(meterTextRecognizerProvider)
          .read(path, frame: frame);
    } on Object {
      results = const [];
    }
    if (!mounted) return;
    final check = _check;
    final candidates = pickReadingCandidates(
      results,
      ReadingExpectation(
        digits: widget.meter.digits,
        fractionDigits: widget.meter.fractionDigits,
        previous: night ? check.previous.valueNight : check.previous.value,
        expectedUsage: _expectedUsage(check, night: night),
      ),
      limit: 3,
    );
    final best = candidates.firstOrNull;
    setState(() {
      _recognizingNight = null;
      if (night) {
        _nightCandidates = candidates;
        _ocrNightMissed = candidates.isEmpty;
      } else {
        _candidates = candidates;
        _ocrMissed = candidates.isEmpty;
      }
      if (best == null) return;
      if (best.isConfident) {
        _useCandidate(best, night: night);
      } else if (best.isWholeConfident) {
        _useWholePart(best, night: night);
      }
    });
  }

  /// Fills in the whole part and leaves the cursor after the point, for
  /// the user to type the red digits the recognizer couldn't read.
  void _useWholePart(ReadingCandidate candidate, {required bool night}) {
    final text = '${candidate.value.truncate()}.';
    (night ? _night : _value).value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    if (night) {
      _ocrNightText = text;
      _ocrNightPartial = true;
    } else {
      _ocrText = text;
      _ocrPartial = true;
    }
    (night ? _nightFocus : _valueFocus).requestFocus();
  }

  void _useCandidate(ReadingCandidate candidate, {required bool night}) {
    final text = candidate.value.toString();
    if (night) {
      _night.text = text;
      _ocrNightText = text;
      _ocrNightPartial = false;
    } else {
      _value.text = text;
      _ocrText = text;
      _ocrPartial = false;
    }
  }

  /// Where the value came from: recognized as is, recognized and then
  /// corrected, or typed (FR-13).
  ReadingSource _source({required bool needsNight}) {
    if (_ocrText != null || (_ocrNightText != null && needsNight)) {
      final dayKept = _ocrText == null || _value.text == _ocrText;
      final nightKept =
          _ocrNightText == null || !needsNight || _night.text == _ocrNightText;
      return dayKept && nightKept ? ReadingSource.ocr : ReadingSource.ocrEdited;
    }
    final original = widget.reading;
    if (original == null) return ReadingSource.manual;
    final changed =
        parseDecimalInput(_value.text) != original.value ||
        (needsNight && parseDecimalInput(_night.text) != original.valueNight);
    return original.source == ReadingSource.ocr && changed
        ? ReadingSource.ocrEdited
        : original.source;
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
    final source = _source(needsNight: check.needsNight);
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
              source: source,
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
              source: source,
            ),
          );
        }
      });
      await _keepSamples(value: value, night: night);
      unawaited(HapticFeedback.lightImpact());
      if (mounted) context.pop();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveFailed)));
    }
  }

  /// Keeps the scanned digits with the saved values as recognition
  /// samples, asking the user the first time (stage 2 dataset).
  Future<void> _keepSamples({required Decimal value, Decimal? night}) async {
    final scans = [
      if (_dayScan case final scan? when _ocrText != null)
        (scan, value, _value.text == _ocrText, _candidates),
      if (_nightScan case final scan?
          when _ocrNightText != null && night != null)
        (scan, night, _night.text == _ocrNightText, _nightCandidates),
    ].where((s) => s.$1.frame != null).toList();
    if (scans.isEmpty || !mounted) return;
    final samples = ref.read(recognitionSamplesProvider);
    if (samples.consent == SampleConsent.notAsked) {
      final granted = await _askSampleConsent();
      await samples.setConsent(granted: granted);
    }
    if (samples.consent != SampleConsent.granted) return;
    for (final (scan, saved, kept, candidates) in scans) {
      unawaited(
        samples
            .add(
              photoPath: scan.originalPath,
              frame: scan.frame!,
              sample: RecognitionSample(
                meterType: widget.meter.type.dbName,
                digits: widget.meter.digits,
                fractionDigits: widget.meter.fractionDigits,
                confirmed: saved.toString(),
                source: kept ? 'ocr' : 'ocr_edited',
                candidates: candidates,
              ),
            )
            // A sample is a bonus: never let it get in the way.
            .catchError((Object _) {}),
      );
    }
  }

  Future<bool> _askSampleConsent() async {
    final l10n = context.l10n;
    final granted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Symbols.document_scanner_rounded),
        title: Text(l10n.samplesConsentTitle),
        content: Text(l10n.samplesConsentBody),
        actions: [
          TextButton(
            key: const Key('reading.samples.decline'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.samplesConsentDecline),
          ),
          FilledButton(
            key: const Key('reading.samples.accept'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.samplesConsentAccept),
          ),
        ],
      ),
    );
    return granted ?? false;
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
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            key: const Key('reading.scan'),
            onPressed: _recognizingNight != null
                ? null
                : () => _scan(night: false),
            icon: const Icon(Symbols.document_scanner_rounded),
            label: Text(check.needsNight ? l10n.scanMeterDay : l10n.scanMeter),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('reading.value'),
            controller: _value,
            focusNode: _valueFocus,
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
          _Recognized(
            keyPrefix: 'reading.ocr',
            busy: _recognizingNight == false,
            missed: _ocrMissed,
            partial: _ocrPartial,
            candidates: _candidates,
            selected: _value.text,
            onPick: (c) => setState(() => _useCandidate(c, night: false)),
          ),
          if (check.needsNight) ...[
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('reading.night'),
              controller: _night,
              focusNode: _nightFocus,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [decimalInputFormatter],
              decoration: InputDecoration(
                labelText: l10n.readingValueNight,
                suffixText: unit,
                errorText: valueError(check.nightError, night: true),
                errorMaxLines: 2,
                suffixIcon: IconButton(
                  key: const Key('reading.scan.night'),
                  tooltip: l10n.scanMeterNight,
                  onPressed: _recognizingNight != null
                      ? null
                      : () => _scan(night: true),
                  icon: const Icon(Symbols.document_scanner_rounded),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            _Recognized(
              keyPrefix: 'reading.ocr.night',
              busy: _recognizingNight ?? false,
              missed: _ocrNightMissed,
              partial: _ocrNightPartial,
              candidates: _nightCandidates,
              selected: _night.text,
              onPick: (c) => setState(() => _useCandidate(c, night: true)),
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

/// Progress while recognizing, then the values found to choose from.
class _Recognized extends StatelessWidget {
  const new({
    required this.keyPrefix,
    required this.busy,
    required this.missed,
    required this.partial,
    required this.candidates,
    required this.selected,
    required this.onPick,
  });

  final String keyPrefix;
  final bool busy;
  final bool missed;

  /// Only the whole part was filled in.
  final bool partial;
  final List<ReadingCandidate> candidates;

  /// The field's text: its chip shows as chosen.
  final String selected;
  final ValueChanged<ReadingCandidate> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    if (busy) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          key: Key('$keyPrefix.busy'),
          children: [
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text(l10n.scanRecognizing, style: muted),
          ],
        ),
      );
    }
    if (missed) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          l10n.scanNothingFound,
          key: Key('$keyPrefix.missed'),
          style: muted,
        ),
      );
    }
    if (candidates.isEmpty) return const SizedBox.shrink();
    final locale = l10n.localeName;
    final chips = Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(l10n.scanRecognized, style: muted),
          for (final (i, c) in candidates.indexed)
            ChoiceChip(
              key: Key('$keyPrefix.$i'),
              label: Text(formatDecimal(c.value, locale)),
              selected: c.value.toString() == selected,
              onSelected: (_) => onPick(c),
            ),
        ],
      ),
    );
    if (!partial) return chips;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.scanTypeFraction,
            key: Key('$keyPrefix.partial'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        chips,
      ],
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
        if (path == null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: const SizedBox.square(
              dimension: 96,
              child: ColoredBox(color: Colors.black12),
            ),
          )
        else
          PhotoThumbnail(
            path: path,
            size: 96,
            semanticLabel: l10n.readingPhoto,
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
