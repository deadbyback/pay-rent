import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/money/price_input.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/date_form_field.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/tariffs/data/catalog_update_store.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/data/tariff_catalog.dart';
import 'package:pay_rent/features/tariffs/domain/active_months.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_charges.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_tariff.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/domain/charge_presets.dart';
import 'package:pay_rent/features/tariffs/presentation/charge_labels.dart';
import 'package:pay_rent/features/tariffs/presentation/tariffs_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Longest charge title, as in the `charges` table.
const _maxTitleLength = 100;

/// Adds a charge to the current property, optionally from the suggestion
/// [presetId], or edits [chargeId].
class ChargeFormScreen extends ConsumerWidget {
  const new({this.chargeId, this.presetId, super.key});

  final String? chargeId;
  final String? presetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final property = ref.watch(currentPropertyProvider);
    final meters = ref.watch(allMetersProvider);
    final charge = switch (chargeId) {
      null => const AsyncData<Charge?>(null),
      final id => ref.watch(chargeProvider(id)),
    };
    final presets = presetId == null
        ? const AsyncData(<ChargePreset>[])
        : ref.watch(suggestedChargesProvider);
    // Without the directory the price is typed in, as before.
    final catalog = switch (ref.watch(tariffCatalogProvider)) {
      AsyncData(:final value) => AsyncData(value),
      AsyncError() => const AsyncData(TariffCatalog.empty),
      _ => const AsyncLoading<TariffCatalog>(),
    };
    return switch ((property, meters, charge, presets, catalog)) {
      (AsyncError(), _, _, _, _) ||
      (_, AsyncError(), _, _, _) ||
      (_, _, AsyncError(), _, _) ||
      (_, _, _, AsyncError(), _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.errorGeneric)),
      ),
      (
        AsyncData(value: final p?),
        AsyncData(value: final m),
        AsyncData(value: final c),
        AsyncData(value: final list),
        AsyncData(value: final tariffs),
      )
          // A deleted charge closes the screen.
          when chargeId == null || c != null =>
        _ChargeEditor(
          property: p,
          meters: m,
          charge: c,
          preset: list.where((x) => x.id == presetId).firstOrNull,
          catalog: tariffs,
        ),
      _ => const Scaffold(body: SizedBox.shrink()),
    };
  }
}

class _ChargeEditor extends ConsumerStatefulWidget {
  const new({
    required this.property,
    required this.meters,
    required this.catalog,
    this.charge,
    this.preset,
  });

  final Property property;
  final TariffCatalog catalog;

  /// All meters of the property, replaced ones included.
  final List<Meter> meters;
  final Charge? charge;
  final ChargePreset? preset;

  @override
  ConsumerState<_ChargeEditor> createState() => _ChargeEditorState();
}

class _ChargeEditorState extends ConsumerState<_ChargeEditor> {
  late final DateTime _today = ref.read(clockProvider).now().toCalendarDate();
  late final _title = TextEditingController(text: widget.charge?.title);
  final _price = TextEditingController();
  late final _capacity = TextEditingController(
    text: switch (widget.charge?.annualCapacity) {
      final c? => c.toString(),
      null => null,
    },
  );
  late ChargeKind _kind;
  String? _meterId;
  late TariffZone _zone;
  late ActiveMonths _months;

  /// Tariffs usually change from the first day of a month.
  late DateTime _validFrom = DateTime.utc(_today.year, _today.month);

  /// Once the user types a title, it no longer follows the meter.
  late var _titleEdited = widget.charge != null;

  /// Gas suppliers the property's meters name, which pick the gas
  /// distribution operator when the place alone does not.
  Set<String> get _gasSupplierIds => {
    for (final m in widget.meters)
      if (m.type == MeterType.gas && !m.isReplaced) ?m.supplier?.supplierId,
  };

  /// The directory's tariff for the chosen meter and zone, or for gas
  /// distribution where the property is, if any.
  CatalogTariff? _suggested;

  /// Once the user types a price, it no longer follows the directory.
  var _priceEdited = false;
  var _submitted = false;
  var _saving = false;

  bool get _isNew => widget.charge == null;

  /// Meters a charge can be billed by: those in service, plus the one an
  /// existing charge already uses.
  List<Meter> get _meterChoices => [
    for (final m in widget.meters)
      if (!m.isReplaced || m.id == widget.charge?.meterId) m,
  ];

  Meter? get _meter => widget.meters.where((m) => m.id == _meterId).firstOrNull;

  bool get _meterHasZones =>
      _meter?.schemeAt(_today) == MeterScheme.dayNight ||
      _zone != TariffZone.any;

  @override
  void initState() {
    super.initState();
    final charge = widget.charge;
    final preset = widget.preset;
    _kind = charge?.kind ?? preset?.kind ?? ChargeKind.perUnit;
    _meterId = charge?.meterId ?? preset?.meter?.id;
    _zone = charge?.zone ?? preset?.zone ?? TariffZone.any;
    _months = charge?.activeMonths ?? preset?.activeMonths ?? ActiveMonths.all;
    if (_isNew && _kind == ChargeKind.perUnit && _meterId == null) {
      _selectMeter(_meterChoices.firstOrNull);
    }
  }

  /// Prefills the price and its start day from the directory for the
  /// chosen meter and zone, unless the user typed a price (FR-16).
  void _refreshSuggestion() {
    final meter = _meter;
    _suggested = !_isNew
        ? null
        : switch (_kind) {
            ChargeKind.perUnit when meter != null => widget.catalog.forMeter(
              meter,
              _zone,
            ),
            ChargeKind.perCapacity => widget.catalog.forCapacity(
              widget.property.area,
              supplierIds: _gasSupplierIds,
            ),
            _ => null,
          };
    if (_priceEdited) return;
    if (_suggested case final tariff?) {
      final rate = tariff.rateOn(_today);
      _price.text = formatDecimal(rate.price, context.l10n.localeName);
      _validFrom = rate.validFrom;
    } else if (_isNew) {
      _price.clear();
      _validFrom = DateTime.utc(_today.year, _today.month);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isNew && !_titleEdited) _title.text = _defaultTitle();
    if (_isNew) _refreshSuggestion();
  }

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _capacity.dispose();
    super.dispose();
  }

  String _defaultTitle() {
    final l10n = context.l10n;
    if (_kind == ChargeKind.perUnit) {
      return switch (_meter) {
        final m? => l10n.meterChargeTitle(m.type, _zone),
        null => '',
      };
    }
    return switch (widget.preset) {
      final p? when p.kind == _kind => l10n.presetTitle(p),
      _ => '',
    };
  }

  void _refreshTitle() {
    if (!_titleEdited) _title.text = _defaultTitle();
    _refreshSuggestion();
  }

  void _selectMeter(Meter? meter) {
    _meterId = meter?.id;
    final zones = meter?.schemeAt(_today) == MeterScheme.dayNight;
    if (!zones) {
      _zone = TariffZone.any;
    } else if (_zone == TariffZone.any) {
      _zone = TariffZone.day;
    }
  }

  String? _titleError() =>
      _title.text.trim().isEmpty ? context.l10n.chargeTitleRequired : null;

  String? _priceError() => parsePriceInput(_price.text) == null
      ? context.l10n.chargePriceInvalid(maxPriceScale)
      : null;

  String? _meterError() => _kind == ChargeKind.perUnit && _meter == null
      ? context.l10n.chargeMeterRequired
      : null;

  /// Optional: without it the bill asks for it.
  Decimal? get _annualCapacity => parseDecimalInput(_capacity.text);

  String? _capacityError() =>
      _kind == ChargeKind.perCapacity &&
          _capacity.text.trim().isNotEmpty &&
          (_annualCapacity == null || _annualCapacity! <= Decimal.zero)
      ? context.l10n.chargeCapacityInvalid
      : null;

  String? _monthsError() =>
      _months.isEmpty ? context.l10n.chargeMonthsRequired : null;

  bool get _isValid =>
      _titleError() == null &&
      _meterError() == null &&
      _capacityError() == null &&
      _monthsError() == null &&
      (!_isNew || _priceError() == null);

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (_saving || !_isValid) return;
    setState(() => _saving = true);
    final repository = ref.read(chargeRepositoryProvider);
    final perUnit = _kind == ChargeKind.perUnit;
    final capacity = _kind == ChargeKind.perCapacity ? _annualCapacity : null;
    try {
      if (widget.charge case final charge?) {
        await repository.update(
          charge.copyWith(
            title: _title.text.trim(),
            meterId: perUnit ? _meterId : null,
            zone: perUnit ? _zone : TariffZone.any,
            activeMonths: _months,
            annualCapacity: capacity,
          ),
        );
      } else {
        final created = await repository.create(
          ChargeDraft(
            propertyId: widget.property.id,
            kind: _kind,
            title: _title.text.trim(),
            price: parsePriceInput(_price.text)!,
            validFrom: _validFrom,
            meterId: perUnit ? _meterId : null,
            zone: perUnit ? _zone : TariffZone.any,
            activeMonths: _months,
            annualCapacity: capacity,
          ),
        );
        // Prices the directory already announces for later.
        if (_suggested case final tariff? when !_priceEdited) {
          await CatalogCharges(
            repository,
            widget.catalog,
          ).apply(created.id, tariff.ratesAfter(_validFrom));
        }
      }
      if (mounted) context.pop();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveFailed)));
    }
  }

  Future<bool> _confirm(String title, String? body, String confirmKey) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: Key(confirmKey),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    return confirmed == true && mounted;
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final charge = widget.charge!;
    if (!await _confirm(
      l10n.chargeDeleteTitle(charge.title),
      l10n.chargeDeleteBody,
      'charge.delete.confirm',
    )) {
      return;
    }
    await ref.read(chargeRepositoryProvider).delete(charge.id);
    if (mounted) context.pop();
  }

  Future<void> _addRate() async {
    final rate = await showDialog<TariffRate>(
      context: context,
      builder: (context) => _NewRateDialog(
        unit: context.l10n.priceUnit(_kind, meter: _meter),
        initialDate: DateTime.utc(_today.year, _today.month + 1),
      ),
    );
    if (rate == null || !mounted) return;
    await ref
        .read(chargeRepositoryProvider)
        .setRate(widget.charge!.id, rate.price, validFrom: rate.validFrom);
  }

  Future<void> _deleteRate(TariffRate rate) async {
    if (!await _confirm(
      context.l10n.chargeRateDeleteTitle,
      null,
      'charge.rate.delete.confirm',
    )) {
      return;
    }
    await ref
        .read(chargeRepositoryProvider)
        .deleteRate(widget.charge!.id, validFrom: rate.validFrom);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    String? shown(String? error) => _submitted ? error : null;
    final unit = l10n.priceUnit(_kind, meter: _meter);
    final meters = _meterChoices;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.chargeAddTitle : l10n.chargeEditTitle),
        actions: [
          if (!_isNew)
            IconButton(
              key: const Key('charge.delete'),
              tooltip: l10n.delete,
              onPressed: _saving ? null : _delete,
              icon: const Icon(Symbols.delete_rounded),
            ),
          TextButton(
            key: const Key('charge.save'),
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<ChargeKind>(
            key: const Key('charge.kind'),
            initialValue: _kind,
            decoration: InputDecoration(
              labelText: l10n.chargeKind,
              helperText: _isNew ? null : l10n.chargeKindLocked,
              helperMaxLines: 2,
            ),
            items: [
              for (final kind in ChargeKind.values)
                DropdownMenuItem(
                  value: kind,
                  child: Text(l10n.chargeKindName(kind)),
                ),
            ],
            onChanged: _isNew
                ? (kind) => setState(() {
                    if (kind == null) return;
                    _kind = kind;
                    if (kind == ChargeKind.perUnit && _meter == null) {
                      _selectMeter(meters.firstOrNull);
                    }
                    _refreshTitle();
                  })
                : null,
          ),
          if (_kind == ChargeKind.perUnit) ...[
            const SizedBox(height: 16),
            if (meters.isEmpty)
              Text(
                l10n.chargeMeterRequired,
                key: const Key('charge.noMeters'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              )
            else
              DropdownButtonFormField<String>(
                key: const Key('charge.meter'),
                initialValue: _meterId,
                decoration: InputDecoration(
                  labelText: l10n.chargeMeter,
                  errorText: shown(_meterError()),
                ),
                items: [
                  for (final meter in meters)
                    DropdownMenuItem(
                      value: meter.id,
                      child: Row(
                        children: [
                          UtilityIcon(meter.type, size: 24),
                          const SizedBox(width: 12),
                          Text(
                            [
                              l10n.meterTypeName(meter.type),
                              if (meter.serial case final s?)
                                l10n.meterSerialShort(s),
                            ].join(' · '),
                          ),
                        ],
                      ),
                    ),
                ],
                onChanged: (id) => setState(() {
                  _selectMeter(meters.where((m) => m.id == id).firstOrNull);
                  _refreshTitle();
                }),
              ),
            if (_meterHasZones) ...[
              const SizedBox(height: 16),
              Text(l10n.chargeZone, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<TariffZone>(
                key: const Key('charge.zone'),
                segments: [
                  for (final zone in const [
                    TariffZone.day,
                    TariffZone.night,
                    TariffZone.any,
                  ])
                    ButtonSegment(
                      value: zone,
                      label: Text(l10n.tariffZoneName(zone)),
                    ),
                ],
                selected: {_zone},
                onSelectionChanged: (selection) => setState(() {
                  _zone = selection.single;
                  _refreshTitle();
                }),
              ),
            ],
          ],
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('charge.title'),
            controller: _title,
            maxLength: _maxTitleLength,
            decoration: InputDecoration(
              labelText: l10n.chargeTitle,
              errorText: shown(_titleError()),
              counterText: '',
            ),
            onChanged: (_) => setState(() => _titleEdited = true),
          ),
          if (_kind == ChargeKind.perCapacity) ...[
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('charge.capacity'),
              controller: _capacity,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [decimalInputFormatter],
              decoration: InputDecoration(
                labelText: l10n.chargeCapacity,
                suffixText: l10n.unitCubicMetersPerYear,
                helperText: l10n.chargeCapacityHelper,
                helperMaxLines: 4,
                errorText: shown(_capacityError()),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          if (_kind == ChargeKind.perArea && widget.property.areaM2 == null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.chargeAreaMissing,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (_isNew) ...[
            const SizedBox(height: 16),
            _PriceField(
              fieldKey: const Key('charge.price'),
              controller: _price,
              unit: unit,
              errorText: shown(_priceError()),
              helperText: switch (_suggested) {
                final tariff? => l10n.chargeFromCatalog(
                  tariff.nameIn(l10n.localeName),
                  DateFormat.yMMMd(l10n.localeName)
                      .format(tariff.rateOn(_today).validFrom),
                ),
                null => null,
              },
              onChanged: () => setState(() => _priceEdited = true),
            ),
            const SizedBox(height: 16),
            DateFormField(
              key: const Key('charge.validFrom'),
              label: l10n.chargeValidFrom,
              value: _validFrom,
              firstDate: DateTime.utc(2000),
              lastDate: DateTime.utc(_today.year + 1, 12, 31),
              onChanged: (date) => setState(() {
                _validFrom = date;
                _priceEdited = true;
              }),
            ),
          ],
          const SizedBox(height: 16),
          _SeasonField(
            months: _months,
            errorText: shown(_monthsError()),
            onChanged: (months) => setState(() => _months = months),
          ),
          if (widget.charge case final charge?) ...[
            if (ref.watch(catalogUpdatesProvider).value?[charge.id]
                case final updates?) ...[
              const SizedBox(height: 24),
              _CatalogUpdateCard(
                rates: updates,
                kind: charge.kind,
                meter: _meter,
                onApply: () => ref
                    .read(catalogChargesProvider.future)
                    .then((c) => c.apply(charge.id, updates)),
                onDismiss: () async {
                  await ref
                      .read(catalogUpdateStoreProvider)
                      .dismiss(charge.id, updates);
                  ref.invalidate(catalogUpdatesProvider);
                },
              ),
            ],
            const SizedBox(height: 24),
            _RateHistory(
              charge: charge,
              meter: _meter,
              today: _today,
              onAdd: _addRate,
              onDelete: _deleteRate,
            ),
          ],
        ],
      ),
    );
  }
}

class _PriceField extends StatelessWidget {
  const new({
    required this.fieldKey,
    required this.controller,
    required this.unit,
    required this.onChanged,
    this.errorText,
    this.helperText,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String unit;
  final String? errorText;
  final String? helperText;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final symbol = MoneyFormat(context.l10n.localeName).symbol;
    return TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [decimalInputFormatter],
      decoration: InputDecoration(
        labelText: context.l10n.chargePrice,
        suffixText: unit.isEmpty ? symbol : '$symbol/$unit',
        errorText: errorText,
        errorMaxLines: 2,
        helperText: helperText,
        helperMaxLines: 3,
      ),
      onChanged: (_) => onChanged(),
    );
  }
}

/// "All year" or a set of months, for seasonal charges (FR-17).
class _SeasonField extends StatelessWidget {
  const new({required this.months, required this.onChanged, this.errorText});

  final ActiveMonths months;
  final ValueChanged<ActiveMonths> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = DateFormat.MMM(l10n.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const Key('charge.allYear'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.chargeAllYear),
          subtitle: Text(l10n.chargeSeasonHelper),
          value: months.isAllYear,
          onChanged: (allYear) => onChanged(
            allYear ? ActiveMonths.all : ActiveMonths.heatingSeason,
          ),
        ),
        if (!months.isAllYear) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var month = 1; month <= 12; month++)
                FilterChip(
                  key: Key('charge.month.$month'),
                  label: Text(format.format(DateTime(2026, month))),
                  selected: months.contains(month),
                  onSelected: (_) => onChanged(months.toggle(month)),
                ),
            ],
          ),
          if (errorText case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Prices of a charge, newest first, with the one in effect today marked.
class _RateHistory extends StatelessWidget {
  const new({
    required this.charge,
    required this.meter,
    required this.today,
    required this.onAdd,
    required this.onDelete,
  });

  final Charge charge;
  final Meter? meter;
  final DateTime today;
  final VoidCallback onAdd;
  final ValueChanged<TariffRate> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final money = MoneyFormat(l10n.localeName);
    final dates = DateFormat.yMMMd(l10n.localeName);
    final current = charge.rateAt(today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.chargeRates, style: theme.textTheme.titleMedium),
            ),
            TextButton.icon(
              key: const Key('charge.rate.add'),
              onPressed: onAdd,
              icon: const Icon(Symbols.add_rounded),
              label: Text(l10n.chargeRateAdd),
            ),
          ],
        ),
        for (final rate in charge.rates.reversed)
          ListTile(
            key: Key('charge.rate.${rate.validFrom.toIso8601String()}'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.priceWithUnit(
                money.formatPrice(rate.price),
                charge.kind,
                meter: meter,
              ),
            ),
            subtitle: Text(
              [
                l10n.chargeRateSince(dates.format(rate.validFrom)),
                if (rate == current) l10n.chargeRateCurrent,
                if (rate.validFrom.isAfter(today)) l10n.chargeRateUpcoming,
              ].join(' · '),
            ),
            trailing: charge.rates.length > 1
                ? IconButton(
                    key: Key(
                      'charge.rate.delete.${rate.validFrom.toIso8601String()}',
                    ),
                    tooltip: l10n.delete,
                    onPressed: () => onDelete(rate),
                    icon: const Icon(Symbols.delete_rounded),
                  )
                : null,
          ),
      ],
    );
  }
}

/// Asks for a new price and the day it starts.
class _NewRateDialog extends StatefulWidget {
  const new({required this.unit, required this.initialDate});

  final String unit;
  final DateTime initialDate;

  @override
  State<_NewRateDialog> createState() => _NewRateDialogState();
}

class _NewRateDialogState extends State<_NewRateDialog> {
  final _price = TextEditingController();
  late DateTime _date = widget.initialDate;
  var _submitted = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _submit() {
    final price = parsePriceInput(_price.text);
    if (price == null) {
      setState(() => _submitted = true);
      return;
    }
    Navigator.of(context).pop(TariffRate(price: price, validFrom: _date));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invalid = parsePriceInput(_price.text) == null;
    return AlertDialog(
      title: Text(l10n.chargeRateAdd),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PriceField(
            fieldKey: const Key('charge.rate.price'),
            controller: _price,
            unit: widget.unit,
            errorText: _submitted && invalid
                ? l10n.chargePriceInvalid(maxPriceScale)
                : null,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 16),
          DateFormField(
            key: const Key('charge.rate.date'),
            label: l10n.chargeValidFrom,
            value: _date,
            firstDate: DateTime.utc(2000),
            lastDate: DateTime.utc(widget.initialDate.year + 1, 12, 31),
            onChanged: (date) => setState(() => _date = date),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('charge.rate.save'),
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// A newer price the directory publishes for this charge, with a button
/// to add it to the price history.
class _CatalogUpdateCard extends StatelessWidget {
  const new({
    required this.rates,
    required this.kind,
    required this.meter,
    required this.onApply,
    required this.onDismiss,
  });

  final List<CatalogRate> rates;
  final ChargeKind kind;
  final Meter? meter;
  final VoidCallback onApply;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final money = MoneyFormat(l10n.localeName);
    final dates = DateFormat.yMMMd(l10n.localeName);
    final rate = rates.last;
    return Card.filled(
      key: const Key('charge.catalogUpdate'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.chargeCatalogUpdate(
                l10n.priceWithUnit(
                  money.formatPrice(rate.price),
                  kind,
                  meter: meter,
                ),
                dates.format(rate.validFrom),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: const Key('charge.catalogUpdate.dismiss'),
                  onPressed: onDismiss,
                  child: Text(l10n.catalogUpdatesDismiss),
                ),
                TextButton(
                  key: const Key('charge.catalogUpdate.apply'),
                  onPressed: onApply,
                  child: Text(l10n.chargeCatalogApply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
