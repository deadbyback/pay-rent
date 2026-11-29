import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/date_form_field.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_validation.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/readings/presentation/reading_labels.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/features/readings/presentation/readings_use_cases.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Replaces [meterId] with a new meter of the same type (FR-6).
class ReplaceMeterScreen extends ConsumerWidget {
  const new({required this.meterId, super.key});

  final String meterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meter = ref.watch(meterProvider(meterId));
    final readings = ref.watch(meterReadingsProvider(meterId));
    return switch ((meter, readings)) {
      (AsyncData(value: final m?), AsyncData(value: final list))
          when !m.isReplaced =>
        _ReplaceEditor(meter: m, readings: list),
      (AsyncError(), _) || (_, AsyncError()) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.errorGeneric)),
      ),
      // Loading, or already replaced and the screen is closing.
      _ => const Scaffold(body: SizedBox.shrink()),
    };
  }
}

class _ReplaceEditor extends ConsumerStatefulWidget {
  const new({required this.meter, required this.readings});

  final Meter meter;
  final List<Reading> readings;

  @override
  ConsumerState<_ReplaceEditor> createState() => _ReplaceEditorState();
}

class _ReplaceEditorState extends ConsumerState<_ReplaceEditor> {
  late final DateTime _today = ref.read(clockProvider).now().toCalendarDate();
  late DateTime _date = _today;
  final _finalValue = TextEditingController();
  final _finalNight = TextEditingController();
  final _serial = TextEditingController();
  final _initial = TextEditingController(text: '0');
  final _initialNight = TextEditingController(text: '0');
  var _submitted = false;
  var _saving = false;

  Meter get _meter => widget.meter;

  bool get _dayNight => _meter.schemeAt(_date) == MeterScheme.dayNight;

  bool get _hasFinal => _finalValue.text.trim().isNotEmpty;

  /// The old meter's final reading, checked like any other reading.
  ReadingCheck get _finalCheck => checkReading(
    meter: _meter,
    others: widget.readings,
    takenAt: _date,
    today: _today,
    value: parseDecimalInput(_finalValue.text),
    valueNight: parseDecimalInput(_finalNight.text),
  );

  /// The new meter cannot start before the old one's last reading.
  DateTime get _firstDate =>
      widget.readings.lastOrNull?.takenAt ?? _meter.installedAt;

  @override
  void dispose() {
    for (final c in [_finalValue, _finalNight, _serial, _initial]) {
      c.dispose();
    }
    _initialNight.dispose();
    super.dispose();
  }

  String? _initialError(TextEditingController controller) {
    final l10n = context.l10n;
    final value = parseDecimalInput(controller.text);
    if (value == null) return l10n.numberInvalid;
    final error = validateReading(
      value,
      digits: _meter.digits,
      fractionDigits: _meter.fractionDigits,
    );
    return error == null
        ? null
        : l10n.readingErrorMessage(
            error,
            digits: _meter.digits,
            fractionDigits: _meter.fractionDigits,
          );
  }

  String? _dateError() {
    if (_date.isBefore(_firstDate)) {
      return context.l10n.meterReplaceDateTooEarly;
    }
    if (_hasFinal) {
      return switch (_finalCheck.dateError) {
        null => null,
        final e => context.l10n.readingDateErrorMessage(e),
      };
    }
    return null;
  }

  String? _finalError({required bool night}) {
    if (!_hasFinal) return null;
    final check = _finalCheck;
    final error = night ? check.nightError : check.valueError;
    if (error == null) return null;
    final compared = switch (error) {
      ReadingValueError.belowPrevious =>
        night ? check.previous.valueNight : check.previous.value,
      _ => null,
    };
    return context.l10n.readingValueErrorMessage(
      error,
      _meter,
      compared: compared,
    );
  }

  bool get _isValid =>
      _dateError() == null &&
      _finalError(night: false) == null &&
      (!_dayNight || _finalError(night: true) == null) &&
      _initialError(_initial) == null &&
      (!_dayNight || _initialError(_initialNight) == null);

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (_saving || !_isValid) return;
    setState(() => _saving = true);
    final serial = _serial.text.trim();
    try {
      final replacement = await ref
          .read(replaceMeterProvider)
          .call(
            _meter,
            replacedAt: _date,
            initialValue: parseDecimalInput(_initial.text)!,
            initialValueNight: _dayNight
                ? parseDecimalInput(_initialNight.text)
                : null,
            finalValue: _hasFinal ? parseDecimalInput(_finalValue.text) : null,
            finalValueNight: _hasFinal && _dayNight
                ? parseDecimalInput(_finalNight.text)
                : null,
            serial: serial.isEmpty ? null : serial,
          );
      if (mounted) {
        context.pushReplacement(AppRoutes.meterDetail(replacement.id));
      }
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
    final unit = l10n.unitLabel(_meter.unit);
    String? shown(String? error) => _submitted ? error : null;

    Widget number(
      String key,
      TextEditingController controller,
      String label, {
      String? error,
      String? helper,
    }) => TextFormField(
      key: Key(key),
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [decimalInputFormatter],
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        suffixText: unit,
        errorText: shown(error),
        errorMaxLines: 2,
        helperMaxLines: 2,
      ),
      onChanged: (_) => setState(() {}),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.meterReplaceTitle(l10n.meterTypeName(_meter.type))),
        actions: [
          TextButton(
            key: const Key('replace.save'),
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.meterReplaceBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          DateFormField(
            key: const Key('replace.date'),
            label: l10n.meterReplaceDate,
            value: _date,
            firstDate: _firstDate,
            lastDate: _today,
            errorText: shown(_dateError()),
            onChanged: (date) => setState(() => _date = date),
          ),
          const SizedBox(height: 24),
          Text(l10n.meterReplaceOld, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          number(
            'replace.finalValue',
            _finalValue,
            _dayNight ? l10n.readingValueDay : l10n.meterReplaceFinal,
            helper: l10n.meterReplaceFinalHelper,
            error: _finalError(night: false),
          ),
          if (_dayNight) ...[
            const SizedBox(height: 16),
            number(
              'replace.finalNight',
              _finalNight,
              l10n.readingValueNight,
              error: _finalError(night: true),
            ),
          ],
          const SizedBox(height: 24),
          Text(l10n.meterReplaceNew, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          number(
            'replace.initial',
            _initial,
            _dayNight ? l10n.meterInitialReadingDay : l10n.meterInitialReading,
            error: _initialError(_initial),
          ),
          if (_dayNight) ...[
            const SizedBox(height: 16),
            number(
              'replace.initialNight',
              _initialNight,
              l10n.meterInitialReadingNight,
              error: _initialError(_initialNight),
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('replace.serial'),
            controller: _serial,
            maxLength: MeterLimits.maxSerialLength,
            decoration: InputDecoration(
              labelText: l10n.meterSerial,
              helperText: l10n.optional,
              counterText: '',
            ),
          ),
        ],
      ),
    );
  }
}
