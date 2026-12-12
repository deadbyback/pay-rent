import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/motion/motion.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/date_form_field.dart';
import 'package:pay_rent/core/widgets/night/night_banner.dart';
import 'package:pay_rent/core/widgets/photo_viewer.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/meters/presentation/widgets/drum_field.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/data/onnx_drum_nets.dart';
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:pay_rent/features/ocr/data/scan_frame_store.dart';
import 'package:pay_rent/features/ocr/domain/drum_candidate.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/features/ocr/presentation/scan_screen.dart';
import 'package:pay_rent/features/ocr/presentation/widgets/reading_alternatives.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/data/photo_date.dart';
import 'package:pay_rent/features/readings/data/photo_picker.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/readings/presentation/reading_labels.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/features/statements/domain/statement_calculator.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/presentation/tariffs_providers.dart';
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

  /// When the screen opened, for the design test's entry time.
  final _opened = Stopwatch()..start();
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

  /// When [_pendingPhoto] was taken or picked.
  DateTime? _pendingPhotoAt;

  /// The date the user had before a gallery photo set its own; `null`
  /// when the date is not the photo's.
  DateTime? _dateBeforePhoto;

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

  /// Attaches a photo. One of an empty reading is also read for digits.
  Future<void> _pickPhoto(PhotoSource source, {bool night = false}) async {
    final path = await ref.read(photoPickerProvider).pick(source);
    if (path == null || !mounted) return;
    setState(() {
      _pendingPhoto = path;
      _pendingPhotoAt = ref.read(clockProvider).now();
    });
    if (source == PhotoSource.gallery) await _usePhotoDate(path);
    if (!mounted) return;
    final empty = (night ? _night : _value).text.trim().isEmpty;
    if (empty) await _recognize(path, night: night);
  }

  /// A gallery photo may be an old one: the camera's date in it becomes
  /// the photo's time and, for a new reading, the reading's date.
  Future<void> _usePhotoDate(String path) async {
    final at = await ref.read(photoDateReaderProvider).takenAt(path);
    if (at == null || !mounted || _pendingPhoto != path) return;
    final day = at.toCalendarDate();
    final fits =
        _isNew &&
        !day.isAfter(_today) &&
        !day.isBefore(widget.meter.installedAt);
    setState(() {
      _pendingPhotoAt = at;
      if (!fits || day == _takenAt) return;
      _dateBeforePhoto ??= _takenAt;
      _takenAt = day;
    });
  }

  /// The meter's name for the camera, with the zone on day/night meters.
  String _scanTitle({required bool night, required bool needsNight}) {
    final l10n = context.l10n;
    final name = l10n.meterTypeName(widget.meter.type);
    if (!needsNight) return name;
    return '$name · ${night ? l10n.readingValueNight : l10n.readingValueDay}';
  }

  /// What the zone showed last time, for the camera.
  String? _scanSubtitle(ReadingCheck check, {required bool night}) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final last = night ? check.previous.valueNight : check.previous.value;
    if (last == null) return null;
    return l10n.scanLastReading(
      formatDecimal(last, locale),
      DateFormat.MMMd(locale).format(check.previous.takenAt),
    );
  }

  Future<void> _scan({required bool night}) async {
    final frames = ref.read(scanFrameStoreProvider);
    final check = _check;
    final outcome = await ref
        .read(meterCameraProvider)
        .capture(
          context,
          frame: frames.frameFor(widget.meter.id),
          title: _scanTitle(night: night, needsNight: check.needsNight),
          subtitle: _scanSubtitle(check, night: night),
          expectation: _expectation(check, night: night),
        );
    if (outcome == null || !mounted) return;
    final ScanCapture capture;
    switch (outcome) {
      case ScanTypeInstead():
        return (night ? _nightFocus : _valueFocus).requestFocus();
      case final ScanCapture shot:
        capture = shot;
    }
    // Next month the frame is already where this meter needs it. A frame
    // on a gallery photo says nothing about where the camera should aim.
    if (capture.frame case final frame? when !capture.fromGallery) {
      unawaited(frames.save(widget.meter.id, frame.fraction));
    }
    setState(() {
      _pendingPhoto = capture.photoPath;
      _pendingPhotoAt = ref.read(clockProvider).now();
      if (night) {
        _nightScan = capture;
      } else {
        _dayScan = capture;
      }
    });
    if (capture.fromGallery) {
      await _usePhotoDate(capture.originalPath);
      if (!mounted) return;
    }
    // The gallery photo was read with this very frame while it was aimed:
    // reading it again would give the same.
    if (capture.fromGallery && capture.candidates.isNotEmpty) {
      final withDrums = await _withDrums(
        capture.originalPath,
        frame: capture.frame,
        candidates: capture.candidates,
        night: night,
      );
      if (!mounted) return;
      setState(() => _applyCandidates(withDrums, night: night));
      return;
    }
    await _recognize(
      capture.originalPath,
      night: night,
      frame: capture.frame,
      live: capture.candidates,
    );
  }

  ReadingExpectation _expectation(ReadingCheck check, {required bool night}) =>
      ReadingExpectation(
        digits: widget.meter.digits,
        fractionDigits: widget.meter.fractionDigits,
        // Electricity displays often show a digit more than the type's 5.
        maxDigits: widget.meter.type == MeterType.electricity
            ? widget.meter.digits + 1
            : null,
        serial: widget.meter.serial,
        previous: night ? check.previous.valueNight : check.previous.value,
        expectedUsage: _expectedUsage(check, night: night),
      );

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

  /// Reads [path] for digits and fills the zone in. [live] is what the
  /// camera read before the shot: it stands in when the photo itself
  /// reads less surely, as when the hand moved at the shutter.
  Future<void> _recognize(
    String path, {
    required bool night,
    ViewFrame? frame,
    List<ReadingCandidate> live = const [],
  }) async {
    setState(() => _recognizingNight = night);
    List<OcrResult> results;
    try {
      results = await ref
          .read(meterTextRecognizerProvider)
          .readThoroughly(
            path,
            frame: frame,
            expectation: _expectation(_check, night: night),
          );
    } on Object {
      results = const [];
    }
    if (!mounted) return;
    final candidates = await _withDrums(
      path,
      frame: frame,
      candidates: mergeCandidates(
        pickReadingCandidates(
          results,
          _expectation(_check, night: night),
          limit: 3,
        ),
        live,
      ),
      night: night,
    );
    if (!mounted) return;
    setState(() {
      _recognizingNight = null;
      _applyCandidates(candidates, night: night);
    });
  }

  /// Adds what the drum model reads from the framed photo, when the model
  /// is on the phone (an experiment, see [drumPipelineProvider]).
  Future<List<ReadingCandidate>> _withDrums(
    String path, {
    required ViewFrame? frame,
    required List<ReadingCandidate> candidates,
    required bool night,
  }) async {
    try {
      final pipeline = await ref.read(drumPipelineProvider.future);
      if (pipeline == null) {
        _drumNote('модель: файлов нет или не открылись');
        return candidates;
      }
      final reading = await pipeline.read(path, frame: frame);
      _drumNote(
        reading == null
            ? 'модель: фото не прочитано'
            : 'модель: ${reading.text} '
                  '(ср. ${reading.meanConfidence.toStringAsFixed(2)})',
      );
      return withDrumReading(
        candidates,
        reading,
        _expectation(_check, night: night),
      );
    } on Object catch (error, stack) {
      _drumNote('модель: ошибка $error');
      debugPrint('$stack');
      return candidates;
    }
  }

  /// Debug builds only: tells what the drum model did, so a test on the
  /// phone shows whether it ran at all.
  void _drumNote(String note) {
    debugPrint('[drums] $note');
    if (!kDebugMode || !mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(note)));
  }

  /// Offers [candidates] for the zone and fills in the best one if it is
  /// sure enough. Call inside setState.
  void _applyCandidates(
    List<ReadingCandidate> candidates, {
    required bool night,
  }) {
    if (night) {
      _nightCandidates = candidates;
      _ocrNightMissed = candidates.isEmpty;
    } else {
      _candidates = candidates;
      _ocrMissed = candidates.isEmpty;
    }
    final best = candidates.firstOrNull;
    if (best == null) return;
    if (best.isConfident) {
      _useCandidate(best, night: night);
    } else if (best.isWholeConfident) {
      _useWholePart(best, night: night);
    }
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
    _pendingPhotoAt = null;
    _photoId = null;
    // The date came with the photo, so it goes with it.
    if (_dateBeforePhoto case final before?) _takenAt = before;
    _dateBeforePhoto = null;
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
              .import(
                path,
                takenAt: _pendingPhotoAt ?? ref.read(clockProvider).now(),
              );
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
      ref
          .read(designMetricsProvider)
          .readingSaved(
            source: source,
            elapsed: widget.reading == null ? _opened.elapsed : null,
          );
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

    final scanned = _dayScan != null || _nightScan != null;
    final recognized = _ocrText != null || _ocrNightText != null;
    final busy = _recognizingNight != null;
    final charges =
        ref.watch(propertyChargesProvider(meter.propertyId)).value ??
        const <Charge>[];
    final hasPhoto = _pendingPhoto != null || _photoId != null;

    return Scaffold(
      appBar: AppBar(
        title: scanned
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.readingConfirmTitle),
                  Text(
                    l10n.meterTypeName(meter.type),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            : Text(l10n.meterTypeName(meter.type)),
        actions: [
          if (!_isNew)
            IconButton(
              key: const Key('reading.delete'),
              tooltip: l10n.delete,
              onPressed: _saving ? null : _delete,
              icon: const Icon(Symbols.delete_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                if (hasPhoto) ...[
                  _PhotoStrip(
                    pendingPath: _pendingPhoto,
                    photoId: _photoId,
                    takenAt: _pendingPhoto != null
                        ? DateFormat.MMMd(locale)
                              .add_Hm()
                              .format(_pendingPhotoAt ?? _today)
                        : DateFormat.MMMd(locale).format(_takenAt),
                    onRemove: _removePhoto,
                  ),
                  const SizedBox(height: 16),
                ],
                _SourceChip(
                  keyPrefix: 'reading.ocr',
                  busy: _recognizingNight == false,
                  missed: _ocrMissed,
                  partial: _ocrPartial && _value.text == _ocrText,
                  recognizedText: _ocrText,
                  text: _value.text,
                ),
                DrumField(
                  fieldKey: const Key('reading.value'),
                  controller: _value,
                  focusNode: _valueFocus,
                  autofocus: _isNew && !widget.scanFirst,
                  digits: meter.digits,
                  fractionDigits: meter.fractionDigits,
                  ghost: previous.value,
                  label: check.needsNight
                      ? l10n.readingValueDay
                      : l10n.readingValue,
                  unit: unit,
                  centered: true,
                  errorText: valueError(check.valueError, night: false),
                  onChanged: (_) => setState(() {}),
                ),
                ReadingAlternatives(
                  keyPrefix: 'reading.ocr',
                  candidates: _candidates,
                  selected: _value.text,
                  onPick: (c) => setState(() => _useCandidate(c, night: false)),
                ),
                ?_belowPreviousBanner(check, night: false),
                if (check.needsNight) ...[
                  const SizedBox(height: 20),
                  _SourceChip(
                    keyPrefix: 'reading.ocr.night',
                    busy: _recognizingNight ?? false,
                    missed: _ocrNightMissed,
                    partial: _ocrNightPartial && _night.text == _ocrNightText,
                    recognizedText: _ocrNightText,
                    text: _night.text,
                  ),
                  DrumField(
                    fieldKey: const Key('reading.night'),
                    controller: _night,
                    focusNode: _nightFocus,
                    digits: meter.digits,
                    fractionDigits: meter.fractionDigits,
                    ghost: previous.valueNight,
                    label: l10n.readingValueNight,
                    unit: unit,
                    centered: true,
                    errorText: valueError(check.nightError, night: true),
                    trailing: IconButton(
                      key: const Key('reading.scan.night'),
                      tooltip: l10n.scanMeterNight,
                      onPressed: busy ? null : () => _scan(night: true),
                      icon: const Icon(Symbols.document_scanner_rounded),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  ReadingAlternatives(
                    keyPrefix: 'reading.ocr.night',
                    candidates: _nightCandidates,
                    selected: _night.text,
                    onPick: (c) =>
                        setState(() => _useCandidate(c, night: true)),
                  ),
                  ?_belowPreviousBanner(check, night: true),
                ],
                const SizedBox(height: 20),
                _Facts(
                  meter: meter,
                  check: check,
                  takenAt: _takenAt,
                  dayUsage: _zoneUsage(check, night: false),
                  nightUsage: _zoneUsage(check, night: true),
                  averageUsage: check.averageUsage,
                  charges: charges,
                ),
                if (meter.supplier case final supplier? when _isNew) ...[
                  const SizedBox(height: 8),
                  _SupplierDeadline(
                    window: supplier.window.current(_today),
                    open: supplier.window.isOpen(_today),
                  ),
                ],
                if (check.anomaly case final anomaly?) ...[
                  const SizedBox(height: 12),
                  _Banner(
                    key: const Key('reading.anomaly'),
                    tone: _BannerTone.warning,
                    text: _anomalyText(anomaly),
                  ),
                ],
                if (check.missedMonths.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _missedBanner(check),
                ],
                const SizedBox(height: 20),
                DateFormField(
                  key: const Key('reading.date'),
                  label: l10n.readingDate,
                  value: _takenAt,
                  firstDate: meter.installedAt,
                  lastDate: _today,
                  helperText: _dateBeforePhoto != null
                      ? l10n.readingDateFromPhoto
                      : null,
                  errorText: _submitted && check.dateError != null
                      ? l10n.readingDateErrorMessage(check.dateError!)
                      : null,
                  onChanged: (date) => setState(() {
                    _takenAt = date;
                    _dateBeforePhoto = null;
                  }),
                ),
                if (!hasPhoto) ...[
                  const SizedBox(height: 24),
                  Text(l10n.readingPhoto, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  _PhotoButtons(onPick: _pickPhoto),
                ],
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
          ),
          // Above the keyboard, so Confirm is always at hand.
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    key: const Key('reading.scan'),
                    onPressed: busy ? null : () => _scan(night: false),
                    icon: Icon(
                      _dayScan != null
                          ? Symbols.refresh_rounded
                          : Symbols.photo_camera_rounded,
                    ),
                    label: Text(
                      _dayScan != null ? l10n.scanRetake : l10n.scanShort,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: const Key('reading.save'),
                      onPressed: _saving ? null : _save,
                      child: Text(recognized ? l10n.readingConfirm : l10n.save),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Recognized digits that look off get a hint about the drums.
  String _anomalyText(UsageAnomaly anomaly) {
    final l10n = context.l10n;
    final scannedKept =
        (_ocrText != null && _value.text == _ocrText) ||
        (_ocrNightText != null && _night.text == _ocrNightText);
    if (scannedKept) return l10n.readingAnomalyScanned;
    return switch (anomaly) {
      UsageAnomaly.high => l10n.readingAnomaly(anomalyFactor),
      UsageAnomaly.low => l10n.readingAnomalyLow,
    };
  }

  /// No reading in the months before this one. When only the month just
  /// before is missing, the reading can be moved to its last day: people
  /// often read on the 1st for the month that ended.
  Widget _missedBanner(ReadingCheck check) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final months = check.missedMonths
        .map(
          (m) => m.year == _takenAt.year
              ? DateFormat.LLLL(locale).format(m)
              : DateFormat.yMMMM(locale).format(m),
        )
        .join(', ');
    final lastDay = DateTime.utc(_takenAt.year, _takenAt.month, 0);
    final canMove =
        _isNew &&
        check.missedMonths.last == DateTime.utc(lastDay.year, lastDay.month) &&
        lastDay.isAfter(check.previous.takenAt) &&
        !_others.any((r) => r.takenAt == lastDay);
    return _Banner(
      key: const Key('reading.missed'),
      tone: _BannerTone.info,
      text: l10n.readingMissedMonths(months),
      action: canMove
          ? TextButton(
              key: const Key('reading.missed.move'),
              onPressed: () => setState(() => _takenAt = lastDay),
              child: Text(
                l10n.readingMoveToDate(DateFormat.MMMd(locale).format(lastDay)),
              ),
            )
          : null,
    );
  }

  /// The recognizer's best value is below the previous reading, so it
  /// wasn't filled in: the previous reading may be a typo. Offers to use
  /// the value anyway or to fix the previous reading.
  Widget? _belowPreviousBanner(ReadingCheck check, {required bool night}) {
    final best = (night ? _nightCandidates : _candidates).firstOrNull;
    final previous = night ? check.previous.valueNight : check.previous.value;
    final field = night ? _night : _value;
    if (best == null || !best.belowPrevious || previous == null) return null;
    if (field.text == best.value.toString()) return null;
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final previousReading = _others
        .where((r) => r.takenAt == check.previous.takenAt)
        .firstOrNull;
    final prefix = night ? 'reading.ocr.night.below' : 'reading.ocr.below';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _Banner(
        key: Key(prefix),
        tone: _BannerTone.warning,
        text: l10n.readingOcrBelowPrevious(
          formatDecimal(best.value, locale),
          formatDecimal(previous, locale),
        ),
        action: Wrap(
          alignment: WrapAlignment.end,
          children: [
            if (previousReading != null)
              TextButton(
                key: Key('$prefix.edit'),
                onPressed: () => context.push(
                  AppRoutes.readingEdit(widget.meter.id, previousReading.id),
                ),
                child: Text(l10n.readingEditPrevious),
              ),
            TextButton(
              key: Key('$prefix.use'),
              onPressed: () =>
                  setState(() => _useCandidate(best, night: night)),
              child: Text(l10n.readingOcrUseAnyway),
            ),
          ],
        ),
      ),
    );
  }

  /// What the zone used since the previous reading, while its value is
  /// valid.
  Decimal? _zoneUsage(ReadingCheck check, {required bool night}) {
    if (!check.isValid) return null;
    final value = parseDecimalInput((night ? _night : _value).text);
    final before = night ? check.previous.valueNight : check.previous.value;
    if (value == null || before == null) return null;
    if (night && !check.needsNight) return null;
    return value - before;
  }
}

/// What the drum's value is: being read, not read, half read, read or
/// read and then corrected. Nothing for a typed value.
class _SourceChip extends StatelessWidget {
  const new({
    required this.keyPrefix,
    required this.busy,
    required this.missed,
    required this.partial,
    required this.recognizedText,
    required this.text,
  });

  final String keyPrefix;
  final bool busy;
  final bool missed;

  /// Only the whole part was filled in, and the red digits are still
  /// to type.
  final bool partial;

  /// The text recognition put in the field, if any.
  final String? recognizedText;

  /// The field's text now.
  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final chip = switch (this) {
      _ when busy => (
        'busy',
        SizedBox.square(
          dimension: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: scheme.onSecondaryContainer,
          ),
        ),
        l10n.scanRecognizing,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      _ when missed => (
        'missed',
        const Icon(Symbols.help_rounded, size: 16),
        l10n.scanNothingFound,
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
      ),
      _ when partial => (
        'partial',
        const Icon(Symbols.edit_rounded, size: 16),
        l10n.scanTypeFraction,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      _ when recognizedText != null && text == recognizedText => (
        'recognized',
        const Icon(Symbols.document_scanner_rounded, size: 16),
        l10n.scanRecognizedFix,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      _ when recognizedText != null => (
        'edited',
        const Icon(Symbols.edit_rounded, size: 16),
        l10n.scanRecognizedEdited,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      _ => null,
    };
    if (chip == null) return const SizedBox.shrink();
    final (suffix, icon, label, bg, fg) = chip;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: AnimatedSwitcher(
          duration: Motion.of(context, Motion.short),
          child: Container(
            key: Key('$keyPrefix.$suffix'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: fg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Previous value, usage and cost side by side, before saving.
class _Facts extends StatelessWidget {
  const new({
    required this.meter,
    required this.check,
    required this.takenAt,
    required this.dayUsage,
    required this.nightUsage,
    required this.averageUsage,
    required this.charges,
  });

  final Meter meter;
  final ReadingCheck check;
  final DateTime takenAt;
  final Decimal? dayUsage;
  final Decimal? nightUsage;
  final Decimal? averageUsage;

  /// Every charge of the meter's property.
  final List<Charge> charges;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final money = MoneyFormat(locale);
    final previous = check.previous;
    final previousText = [
      formatDecimal(previous.value, locale),
      if (check.needsNight && previous.valueNight != null)
        formatDecimal(previous.valueNight!, locale),
    ].join(' / ');

    final usage = switch ((dayUsage, nightUsage)) {
      (final day?, final night?) =>
        '${formatUsage(day, locale)} / ${formatUsage(night, locale)}',
      (final day?, null) when !check.needsNight => l10n.usageWithUnit(
        day,
        meter.unit,
      ),
      _ => null,
    };

    // Per-unit charges of this meter in force on the reading's day.
    final priced = [
      for (final c in charges)
        if (c.kind == ChargeKind.perUnit &&
            c.meterId == meter.id &&
            c.isActiveIn(takenAt.month))
          if (c.priceAt(takenAt) case final price?) (c, price),
    ];
    Money? cost;
    if (usage != null && priced.isNotEmpty) {
      var total = Money.zero;
      for (final (charge, price) in priced) {
        final quantity = switch (charge.zone) {
          TariffZone.any => dayUsage! + (nightUsage ?? Decimal.zero),
          TariffZone.day => dayUsage!,
          TariffZone.night => nightUsage ?? Decimal.zero,
        };
        total += lineAmount(quantity, price);
      }
      cost = total;
    }
    final unit = l10n.unitLabel(meter.unit);
    final priceText = priced.length == 1
        ? l10n.readingPricePerUnit(money.formatPrice(priced.single.$2), unit)
        : null;

    return Container(
      key: const Key('reading.facts'),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Fact(
              key: const Key('reading.previous'),
              label: l10n.readingFactPrevious,
              value: previousText,
              note: DateFormat.MMMd(locale).format(previous.takenAt),
            ),
            const VerticalDivider(width: 1),
            _Fact(
              key: const Key('reading.usage'),
              label: l10n.readingFactUsage,
              value: usage ?? '—',
              note: averageUsage == null
                  ? null
                  : l10n.readingFactAverage(
                      formatDecimal(averageUsage!, locale),
                    ),
            ),
            const VerticalDivider(width: 1),
            _Fact(
              key: const Key('reading.cost'),
              label: l10n.readingFactCost,
              value: cost == null ? '—' : money.format(cost),
              note: priced.isEmpty ? l10n.readingFactNoTariff : priceText,
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const new({required this.label, required this.value, this.note, super.key});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Column(
          children: [
            Text(label, style: muted, textAlign: TextAlign.center),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: 2),
              Text(
                note!,
                style: muted,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _BannerTone { warning, info }

class _Banner extends StatelessWidget {
  const new({required this.tone, required this.text, this.action, super.key});

  final _BannerTone tone;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    if (context.isNight) {
      return NightBanner(
        kind: switch (tone) {
          _BannerTone.warning => NightBannerKind.due,
          _BannerTone.info => NightBannerKind.info,
        },
        message: text,
        actions: action,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (tone) {
      _BannerTone.warning => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Symbols.warning_rounded,
      ),
      _BannerTone.info => (
        scheme.surfaceContainerHigh,
        scheme.onSurfaceVariant,
        Symbols.event_busy_rounded,
      ),
    };
    return Container(
      padding: EdgeInsets.fromLTRB(16, 16, 16, action == null ? 16 : 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Icon(icon, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text, style: TextStyle(color: fg)),
              ),
            ],
          ),
          ?action,
        ],
      ),
    );
  }
}

/// When the meter's supplier takes readings, so they go out in time.
class _SupplierDeadline extends StatelessWidget {
  const new({required this.window, required this.open});

  final ({DateTime start, DateTime end}) window;

  /// The supplier takes readings today.
  final bool open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dates = DateFormat.MMMd(l10n.localeName);
    final color = open
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return Padding(
      key: const Key('reading.deadline'),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Icon(Symbols.send_rounded, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              open
                  ? l10n.readingSupplierUntil(dates.format(window.end))
                  : l10n.readingSupplierWindow(
                      dates.format(window.start),
                      dates.format(window.end),
                    ),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Buttons to attach a photo.
class _PhotoButtons extends StatelessWidget {
  const new({required this.onPick});

  final ValueChanged<PhotoSource> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
}

/// The attached photo across the top, with when it was taken and a
/// button to remove it. A tap opens it full screen.
class _PhotoStrip extends ConsumerWidget {
  const new({
    required this.pendingPath,
    required this.photoId,
    required this.takenAt,
    required this.onRemove,
  });

  final String? pendingPath;
  final String? photoId;
  final String takenAt;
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
    const height = 112.0;
    return ClipRRect(
      key: const Key('reading.photo.attached'),
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (path == null)
              const ColoredBox(color: Colors.black12)
            else
              Semantics(
                button: true,
                label: l10n.readingPhoto,
                child: GestureDetector(
                  onTap: () => PhotoViewer.open(context, path),
                  child: Hero(
                    tag: PhotoViewer.heroTag(path),
                    child: Image.file(
                      File(path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: Colors.black12,
                        child: Icon(Symbols.broken_image_rounded),
                      ),
                    ),
                  ),
                ),
              ),
            PositionedDirectional(
              top: 4,
              end: 4,
              child: IconButton(
                key: const Key('reading.photo.remove'),
                tooltip: l10n.readingPhotoRemove,
                onPressed: onRemove,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black45,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Symbols.close_rounded, size: 20),
              ),
            ),
            PositionedDirectional(
              end: 8,
              bottom: 6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    takenAt,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
