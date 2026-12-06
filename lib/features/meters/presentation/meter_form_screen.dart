import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/date_form_field.dart';
import 'package:pay_rent/core/widgets/photo_viewer.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/domain/meter_validation.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/meters/presentation/widgets/drum_field.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/features/ocr/presentation/scan_screen.dart';
import 'package:pay_rent/features/ocr/presentation/widgets/reading_alternatives.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/photo_date.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Adds a meter to the current property, or edits [meterId].
class MeterFormScreen extends ConsumerWidget {
  const new({this.meterId, super.key});

  final String? meterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = switch (meterId) {
      null =>
        ref
            .watch(currentPropertyProvider)
            .whenData<_EditorArgs?>(
              (p) => p == null ? null : (propertyId: p.id, meter: null),
            ),
      final id =>
        ref
            .watch(meterProvider(id))
            .whenData<_EditorArgs?>(
              (m) => m == null ? null : (propertyId: m.propertyId, meter: m),
            ),
    };
    return switch (args) {
      AsyncData(:final value?) => _MeterEditor(
        propertyId: value.propertyId,
        meter: value.meter,
      ),
      AsyncError() => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.errorGeneric)),
      ),
      // Loading, or the meter was just deleted and the screen is closing.
      _ => const Scaffold(body: SizedBox.shrink()),
    };
  }
}

typedef _EditorArgs = ({String propertyId, Meter? meter});

class _MeterEditor extends ConsumerStatefulWidget {
  const new({required this.propertyId, this.meter});

  final String propertyId;
  final Meter? meter;

  @override
  ConsumerState<_MeterEditor> createState() => _MeterEditorState();
}

class _MeterEditorState extends ConsumerState<_MeterEditor> {
  final _formKey = GlobalKey<FormState>();
  late final DateTime _today = ref.read(clockProvider).now().toCalendarDate();

  late MeterType _type = widget.meter?.type ?? MeterType.coldWater;
  late MeterScheme _scheme = widget.meter?.latestScheme ?? MeterScheme.single;
  late DateTime _installedAt = widget.meter?.installedAt ?? _today;
  late DateTime _schemeSince = _today;
  late int _digits = widget.meter?.digits ?? _type.digits;
  late int _fractionDigits =
      widget.meter?.fractionDigits ?? _type.fractionDigits;

  late final _serial = TextEditingController(text: widget.meter?.serial);
  late final _unit = TextEditingController(
    text: widget.meter?.unit ?? _type.unit,
  );
  late final _initial = TextEditingController(
    text: widget.meter?.initialValue.toString() ?? '',
  );
  late final _initialNight = TextEditingController(
    text: widget.meter?.initialValueNight?.toString() ?? '',
  );

  var _saving = false;

  /// A picture of the meter showing the initial reading, not saved yet:
  /// a fresh shot or an old photo from the gallery (FR-11).
  String? _pendingPhoto;

  /// When [_pendingPhoto] was taken.
  DateTime? _pendingPhotoAt;

  /// The saved photo, until the user removes or replaces it.
  late String? _photoId = widget.meter?.initialPhotoId;

  /// The start date the user had before a gallery photo set its own;
  /// `null` when the date is not the photo's.
  DateTime? _dateBeforePhoto;

  /// Which zone is being recognized; `null` when idle.
  bool? _recognizingNight;

  /// Recognized values offered for each zone.
  var _candidates = const <ReadingCandidate>[];
  var _nightCandidates = const <ReadingCandidate>[];

  bool get _isNew => widget.meter == null;

  bool get _hasPhoto => _pendingPhoto != null || _photoId != null;

  /// Editing a meter switched its scheme; the change needs a start date.
  bool get _schemeChanged =>
      !_isNew && _type.supportsZones && _scheme != widget.meter!.latestScheme;

  /// The scheme at installation, which decides whether a night initial
  /// reading is needed.
  MeterScheme get _initialScheme {
    final meter = widget.meter;
    if (meter == null) return _type.supportsZones ? _scheme : .single;
    if (_schemeChanged && !_schemeSince.isAfter(_installedAt)) return _scheme;
    return meter.schemeAt(_installedAt);
  }

  bool get _hasNightInitial => _initialScheme == MeterScheme.dayNight;

  @override
  void dispose() {
    _serial.dispose();
    _unit.dispose();
    _initial.dispose();
    _initialNight.dispose();
    super.dispose();
  }

  void _selectType(MeterType type) => setState(() {
    _type = type;
    _unit.text = type.unit;
    _digits = type.digits;
    _fractionDigits = type.fractionDigits;
    if (!type.supportsZones) _scheme = .single;
  });

  String? _validateReading(String? text) {
    final l10n = context.l10n;
    final value = parseDecimalInput(text ?? '');
    if (value == null) return l10n.numberInvalid;
    final error = validateReading(
      value,
      digits: _digits,
      fractionDigits: _fractionDigits,
    );
    return error == null
        ? null
        : l10n.readingErrorMessage(
            error,
            digits: _digits,
            fractionDigits: _fractionDigits,
          );
  }

  /// Reads the initial reading off a photo of the meter: one taken now,
  /// or one from the gallery taken when the user moved in.
  Future<void> _scan({required bool night}) async {
    final l10n = context.l10n;
    final name = l10n.meterTypeName(_type);
    final zone = night ? l10n.readingValueNight : l10n.readingValueDay;
    final expectation = ReadingExpectation(
      digits: _digits,
      fractionDigits: _fractionDigits,
    );
    final outcome = await ref
        .read(meterCameraProvider)
        .capture(
          context,
          title: _hasNightInitial ? '$name · $zone' : name,
          expectation: expectation,
        );
    if (outcome is! ScanCapture || !mounted) return;
    setState(() {
      _pendingPhoto = outcome.photoPath;
      _pendingPhotoAt = ref.read(clockProvider).now();
      _recognizingNight = night;
    });
    if (outcome.fromGallery) await _usePhotoDate(outcome.originalPath);
    // A gallery photo was already read under the frame it was aimed with.
    var candidates = outcome.candidates;
    if (!outcome.fromGallery || candidates.isEmpty) {
      List<OcrResult> results;
      try {
        results = await ref
            .read(meterTextRecognizerProvider)
            .read(outcome.originalPath, frame: outcome.frame);
      } on Object {
        results = const [];
      }
      candidates = mergeCandidates(
        pickReadingCandidates(results, expectation, limit: 3),
        outcome.candidates,
      );
    }
    if (!mounted) return;
    final controller = night ? _initialNight : _initial;
    final best = candidates.firstOrNull;
    String? hint;
    setState(() {
      _recognizingNight = null;
      if (night) {
        _nightCandidates = candidates;
      } else {
        _candidates = candidates;
      }
      if (best == null) {
        hint = l10n.scanNothingFound;
      } else if (best.isConfident) {
        controller.text = best.value.toString();
      } else if (best.isWholeConfident) {
        controller.text = '${best.value.truncate()}.';
        hint = l10n.scanTypeFraction;
      } else {
        hint = l10n.meterInitialPhotoPick;
      }
    });
    if (hint case final text?) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  /// An old gallery photo carries the day it was taken: for a new meter
  /// that is the day the initial reading was true.
  Future<void> _usePhotoDate(String path) async {
    final at = await ref.read(photoDateReaderProvider).takenAt(path);
    if (at == null || !mounted || _pendingPhoto != path) return;
    final day = at.toCalendarDate();
    setState(() {
      _pendingPhotoAt = at;
      if (!_isNew || day.isAfter(_today) || day == _installedAt) return;
      _dateBeforePhoto ??= _installedAt;
      _installedAt = day;
    });
  }

  void _removePhoto() => setState(() {
    _pendingPhoto = null;
    _pendingPhotoAt = null;
    _photoId = null;
    // The date came with the photo, so it goes with it.
    if (_dateBeforePhoto case final before?) _installedAt = before;
    _dateBeforePhoto = null;
  });

  String? get _serialValue {
    final text = _serial.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final initial = parseDecimalInput(_initial.text)!;
    final night = _hasNightInitial
        ? parseDecimalInput(_initialNight.text)
        : null;
    final repository = ref.read(meterRepositoryProvider);
    try {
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
      if (widget.meter case final meter?) {
        await ref.read(transactionRunnerProvider).run(() async {
          await repository.update(
            meter.copyWith(
              unit: _unit.text.trim(),
              digits: _digits,
              fractionDigits: _fractionDigits,
              installedAt: _installedAt,
              initialValue: initial,
              initialValueNight: night,
              initialPhotoId: photoId,
              serial: _serialValue,
            ),
          );
          if (_schemeChanged) {
            await repository.setScheme(
              meter.id,
              _scheme,
              validFrom: _schemeSince,
            );
          }
        });
      } else {
        await repository.create(
          MeterDraft(
            propertyId: widget.propertyId,
            type: _type,
            unit: _unit.text.trim(),
            digits: _digits,
            fractionDigits: _fractionDigits,
            installedAt: _installedAt,
            initialValue: initial,
            initialValueNight: night,
            initialPhotoId: photoId,
            serial: _serialValue,
            scheme: _scheme,
          ),
        );
      }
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
    final meter = widget.meter!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.meterDeleteTitle(l10n.meterTypeName(meter.type))),
        content: Text(l10n.meterDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('meter.delete.confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(meterRepositoryProvider).delete(meter.id);
    // The meter's own screen is gone too: back to the list.
    if (mounted) context.go(AppRoutes.meters);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final unit = l10n.unitLabel(_unit.text.trim());
    final firstDate = DateTime.utc(2000);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.meterAddTitle : l10n.meterEditTitle),
        actions: [
          if (!_isNew)
            IconButton(
              key: const Key('meter.delete'),
              tooltip: l10n.delete,
              onPressed: _saving ? null : _delete,
              icon: const Icon(Symbols.delete_rounded),
            ),
          TextButton(
            key: const Key('meter.save'),
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<MeterType>(
              key: const Key('meter.type'),
              initialValue: _type,
              decoration: InputDecoration(
                labelText: l10n.meterType,
                helperText: _isNew ? null : l10n.meterTypeLocked,
                helperMaxLines: 2,
              ),
              items: [
                for (final type in MeterType.values)
                  DropdownMenuItem(
                    value: type,
                    child: Row(
                      children: [
                        UtilityIcon(type, size: 24),
                        const SizedBox(width: 12),
                        Text(l10n.meterTypeName(type)),
                      ],
                    ),
                  ),
              ],
              onChanged: _isNew
                  ? (type) {
                      if (type != null) _selectType(type);
                    }
                  : null,
            ),
            if (_type.supportsZones) ...[
              const SizedBox(height: 24),
              Text(l10n.meterScheme, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              _SchemeSelector(
                value: _scheme,
                onChanged: (scheme) => setState(() => _scheme = scheme),
              ),
              if (_schemeChanged) ...[
                const SizedBox(height: 16),
                DateFormField(
                  key: const Key('meter.schemeSince'),
                  label: l10n.meterSchemeSince,
                  helperText: l10n.meterSchemeSinceHelper,
                  value: _schemeSince,
                  firstDate: _installedAt,
                  lastDate: _today.add(const Duration(days: 366)),
                  onChanged: (date) => setState(() => _schemeSince = date),
                ),
              ],
            ],
            const SizedBox(height: 24),
            _ReadingField(
              fieldKey: const Key('meter.initial'),
              controller: _initial,
              label: _hasNightInitial
                  ? l10n.meterInitialReadingDay
                  : l10n.meterInitialReading,
              unit: unit,
              digits: _digits,
              fractionDigits: _fractionDigits,
              validator: _validateReading,
              onChanged: (_) => setState(() {}),
              trailing: _ScanButton(
                buttonKey: const Key('meter.initial.scan'),
                busy: _recognizingNight == false,
                enabled: _recognizingNight == null,
                onPressed: () => _scan(night: false),
              ),
            ),
            ReadingAlternatives(
              keyPrefix: 'meter.initial.ocr',
              candidates: _candidates,
              selected: _initial.text,
              onPick: (c) => setState(() => _initial.text = c.value.toString()),
            ),
            if (_hasNightInitial) ...[
              const SizedBox(height: 16),
              _ReadingField(
                fieldKey: const Key('meter.initialNight'),
                controller: _initialNight,
                label: l10n.meterInitialReadingNight,
                unit: unit,
                digits: _digits,
                fractionDigits: _fractionDigits,
                validator: _validateReading,
                onChanged: (_) => setState(() {}),
                trailing: _ScanButton(
                  buttonKey: const Key('meter.initialNight.scan'),
                  busy: _recognizingNight ?? false,
                  enabled: _recognizingNight == null,
                  onPressed: () => _scan(night: true),
                ),
              ),
              ReadingAlternatives(
                keyPrefix: 'meter.initialNight.ocr',
                candidates: _nightCandidates,
                selected: _initialNight.text,
                onPick: (c) =>
                    setState(() => _initialNight.text = c.value.toString()),
              ),
            ],
            if (_hasPhoto) ...[
              const SizedBox(height: 12),
              _InitialPhoto(
                pendingPath: _pendingPhoto,
                photoId: _photoId,
                takenAt: _pendingPhotoAt,
                onRemove: _removePhoto,
              ),
            ] else ...[
              const SizedBox(height: 4),
              Text(
                l10n.meterInitialPhotoHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            DateFormField(
              key: const Key('meter.installedAt'),
              label: l10n.meterInstalledAt,
              helperText: _dateBeforePhoto != null
                  ? l10n.readingDateFromPhoto
                  : l10n.meterInstalledAtHelper,
              value: _installedAt,
              firstDate: firstDate,
              lastDate: _today,
              onChanged: (date) => setState(() {
                _installedAt = date;
                _dateBeforePhoto = null;
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('meter.serial'),
              controller: _serial,
              maxLength: MeterLimits.maxSerialLength,
              decoration: InputDecoration(
                labelText: l10n.meterSerial,
                helperText: l10n.optional,
                counterText: '',
              ),
            ),
            const SizedBox(height: 8),
            _MeterFaceSection(
              // A new type resets the drum layout to its defaults.
              key: ValueKey(_type),
              unit: _unit,
              digits: _digits,
              fractionDigits: _fractionDigits,
              onDigitsChanged: (value) => setState(() => _digits = value),
              onFractionDigitsChanged: (value) =>
                  setState(() => _fractionDigits = value),
              onUnitChanged: () => setState(() {}),
            ),
          ],
        ),
      ),
    );
  }
}

class _SchemeSelector extends StatelessWidget {
  const new({required this.value, required this.onChanged});

  final MeterScheme value;
  final ValueChanged<MeterScheme> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<MeterScheme>(
      segments: [
        for (final scheme in MeterScheme.values)
          ButtonSegment(
            value: scheme,
            label: Text(
              l10n.meterSchemeName(scheme),
              key: Key('meter.scheme.${scheme.name}'),
            ),
          ),
      ],
      selected: {value},
      onSelectionChanged: (selection) => onChanged(selection.single),
    );
  }
}

class _ReadingField extends StatelessWidget {
  const new({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.unit,
    required this.validator,
    required this.digits,
    required this.fractionDigits,
    this.onChanged,
    this.trailing,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String unit;
  final FormFieldValidator<String> validator;
  final int digits;
  final int fractionDigits;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => DrumField(
    fieldKey: fieldKey,
    controller: controller,
    digits: digits,
    fractionDigits: fractionDigits,
    label: label,
    unit: unit,
    validator: validator,
    onChanged: onChanged,
    trailing: trailing,
  );
}

/// Opens the camera, with the gallery a tap away, to read the reading.
class _ScanButton extends StatelessWidget {
  const new({
    required this.buttonKey,
    required this.busy,
    required this.enabled,
    required this.onPressed,
  });

  final Key buttonKey;

  /// This zone is being read right now.
  final bool busy;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    key: buttonKey,
    tooltip: context.l10n.meterInitialPhotoScan,
    onPressed: enabled ? onPressed : null,
    icon: busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Symbols.document_scanner_rounded),
  );
}

/// The photo that proves the initial reading, with a way to drop it.
class _InitialPhoto extends ConsumerWidget {
  const new({
    required this.pendingPath,
    required this.photoId,
    required this.takenAt,
    required this.onRemove,
  });

  final String? pendingPath;
  final String? photoId;
  final DateTime? takenAt;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final path =
        pendingPath ??
        switch (photoId) {
          null => null,
          final id => ref.watch(photoPathProvider(id)).value,
        };
    return Row(
      key: const Key('meter.initial.photo'),
      children: [
        if (path == null)
          const SizedBox.square(dimension: 56)
        else
          PhotoThumbnail(
            path: path,
            size: 56,
            semanticLabel: l10n.readingPhoto,
          ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.meterInitialPhoto, style: theme.textTheme.bodyLarge),
              if (takenAt case final at?)
                Text(
                  DateFormat.yMMMd(l10n.localeName).add_Hm().format(at),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          key: const Key('meter.initial.photo.remove'),
          tooltip: l10n.readingPhotoRemove,
          onPressed: onRemove,
          icon: const Icon(Symbols.close_rounded),
        ),
      ],
    );
  }
}

/// Unit and drum layout. Collapsed, since the type's defaults usually fit.
class _MeterFaceSection extends StatelessWidget {
  const new({
    required this.unit,
    super.key,
    required this.digits,
    required this.fractionDigits,
    required this.onDigitsChanged,
    required this.onFractionDigitsChanged,
    required this.onUnitChanged,
  });

  final TextEditingController unit;
  final int digits;
  final int fractionDigits;
  final ValueChanged<int> onDigitsChanged;
  final ValueChanged<int> onFractionDigitsChanged;
  final VoidCallback onUnitChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ExpansionTile(
      key: const Key('meter.face'),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 16),
      shape: const Border(),
      title: Text(l10n.meterFace),
      subtitle: Text(l10n.meterFaceHelper),
      children: [
        TextFormField(
          key: const Key('meter.unit'),
          controller: unit,
          maxLength: 10,
          decoration: InputDecoration(
            labelText: l10n.meterUnit,
            counterText: '',
          ),
          onChanged: (_) => onUnitChanged(),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? l10n.meterUnitRequired : null,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: const Key('meter.digits'),
                initialValue: digits,
                decoration: InputDecoration(labelText: l10n.meterDigits),
                items: [
                  for (
                    var n = MeterLimits.minDigits;
                    n <= MeterLimits.maxDigits;
                    n++
                  )
                    DropdownMenuItem(value: n, child: Text('$n')),
                ],
                onChanged: (value) {
                  if (value != null) onDigitsChanged(value);
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<int>(
                key: const Key('meter.fractionDigits'),
                initialValue: fractionDigits,
                decoration: InputDecoration(
                  labelText: l10n.meterFractionDigits,
                ),
                items: [
                  for (var n = 0; n <= MeterLimits.maxFractionDigits; n++)
                    DropdownMenuItem(value: n, child: Text('$n')),
                ],
                onChanged: (value) {
                  if (value != null) onFractionDigitsChanged(value);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
