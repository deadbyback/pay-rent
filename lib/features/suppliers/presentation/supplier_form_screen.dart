import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/suppliers/data/supplier_catalog.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';
import 'package:pay_rent/features/suppliers/presentation/supplier_labels.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/presentation/charge_labels.dart';
import 'package:pay_rent/features/tariffs/presentation/tariffs_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Who takes a meter's readings: a supplier from the directory or one of
/// the user's own, the account number and the days readings are accepted.
class SupplierFormScreen extends ConsumerWidget {
  const new({required this.meterId, super.key});

  final String meterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meter = ref.watch(meterProvider(meterId));
    final catalog = ref.watch(supplierCatalogProvider);
    final property = ref.watch(currentPropertyProvider).value;
    return switch ((meter, catalog)) {
      (AsyncData(value: final m?), AsyncData(value: final c)) =>
        _SupplierEditor(
          meter: m,
          catalog: c,
          area: property?.id == m.propertyId ? property?.area : null,
        ),
      (AsyncError(), _) || (_, AsyncError()) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.errorGeneric)),
      ),
      _ => const Scaffold(body: SizedBox.shrink()),
    };
  }
}

/// The dropdown value for a supplier not in the directory.
const _otherId = '';

class _SupplierEditor extends ConsumerStatefulWidget {
  const new({required this.meter, required this.catalog, this.area});

  final Meter meter;
  final SupplierCatalog catalog;

  /// Where the property is; suppliers serving it are listed first.
  final PropertyArea? area;

  @override
  ConsumerState<_SupplierEditor> createState() => _SupplierEditorState();
}

class _SupplierEditorState extends ConsumerState<_SupplierEditor> {
  final _formKey = GlobalKey<FormState>();
  late final List<Supplier> _suppliers = widget.catalog.forType(
    widget.meter.type,
    area: widget.area,
  );

  bool _servesHere(Supplier s) => widget.area != null && s.serves(widget.area!);
  late final MeterSupplier? _initial = widget.meter.supplier;

  late String _supplierId = switch (_initial) {
    null => _suppliers.firstOrNull?.id ?? _otherId,
    final s when widget.catalog.byId(s.supplierId) != null => s.supplierId!,
    _ => _otherId,
  };
  late SubmissionWindow _window =
      _initial?.window ??
      widget.catalog.byId(_supplierId)?.window ??
      SupplierCatalog.defaultWindow(widget.meter.type);
  late final _name = TextEditingController(text: _initial?.name);
  late final _account = TextEditingController(text: _initial?.account);
  late final _link = TextEditingController(text: _initial?.link);
  bool _saving = false;

  Supplier? get _known => widget.catalog.byId(_supplierId);

  @override
  void dispose() {
    _name.dispose();
    _account.dispose();
    _link.dispose();
    super.dispose();
  }

  void _selectSupplier(String id) => setState(() {
    _supplierId = id;
    _window =
        widget.catalog.byId(id)?.window ??
        SupplierCatalog.defaultWindow(widget.meter.type);
  });

  String? _trimmed(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final known = _known;
    await _write(
      MeterSupplier(
        window: _window,
        supplierId: known?.id,
        name: known == null ? _trimmed(_name) : null,
        account: _trimmed(_account),
        link: _trimmed(_link),
      ),
    );
  }

  Future<void> _remove() async {
    setState(() => _saving = true);
    await _write(null);
  }

  Future<void> _write(MeterSupplier? supplier) async {
    try {
      final meter = widget.meter.copyWith(supplier: supplier);
      await ref.read(meterRepositoryProvider).update(meter);
      if (supplier != null) await _addTariffs(meter);
      if (mounted) context.pop();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.saveFailed)));
    }
  }

  /// Once the supplier is known, the meter's tariff comes from the
  /// directory instead of being typed in (FR-16). A missing tariff is not
  /// an error: the user adds the charge by hand.
  Future<void> _addTariffs(Meter meter) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final today = ref.read(clockProvider).now().toCalendarDate();
    try {
      final catalogCharges = await ref.read(catalogChargesProvider.future);
      final created = await catalogCharges.addFor(
        meter,
        title: (zone) => l10n.meterChargeTitle(meter.type, zone),
        today: today,
      );
      if (created.isEmpty) return;
      final price = created.first.latestRate!.price;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.catalogChargesAdded(
              created.length,
              l10n.priceWithUnit(
                MoneyFormat(l10n.localeName).formatPrice(price),
                ChargeKind.perUnit,
                meter: meter,
              ),
            ),
          ),
        ),
      );
    } on Exception {
      return;
    }
  }

  Widget _dayPicker({
    required Key key,
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    final l10n = context.l10n;
    return DropdownButtonFormField<int>(
      key: key,
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (var day = 1; day <= SubmissionWindow.maxDay; day++)
          DropdownMenuItem(
            value: day,
            child: Text(l10n.supplierDayOption(day)),
          ),
        for (var day = -1; day >= SubmissionWindow.minDay; day--)
          DropdownMenuItem(
            value: day,
            child: Text(l10n.supplierDayOption(day)),
          ),
      ],
      onChanged: (day) {
        if (day != null) onChanged(day);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final known = _known;
    final language = l10n.localeName;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.supplierName),
        actions: [
          if (_initial != null)
            IconButton(
              key: const Key('supplier.remove'),
              tooltip: l10n.supplierRemove,
              onPressed: _saving ? null : _remove,
              icon: const Icon(Symbols.link_off_rounded),
            ),
          TextButton(
            key: const Key('supplier.save'),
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
            Text(
              l10n.supplierIntro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              key: const Key('supplier.id'),
              initialValue: _supplierId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.supplierName,
                helperText: widget.area == null || widget.area!.isEmpty
                    ? l10n.supplierAreaHint
                    : null,
                helperMaxLines: 2,
              ),
              selectedItemBuilder: (context) => [
                for (final s in _suppliers)
                  Text(s.nameIn(language), overflow: TextOverflow.ellipsis),
                Text(l10n.supplierOther),
              ],
              items: [
                for (final s in _suppliers)
                  DropdownMenuItem(
                    value: s.id,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(s.nameIn(language)),
                      subtitle: Text(
                        _servesHere(s)
                            ? l10n.supplierServesProperty(s.regions)
                            : s.regions,
                      ),
                      trailing: _servesHere(s)
                          ? Icon(
                              Symbols.where_to_vote_rounded,
                              key: Key('supplier.servesHere.${s.id}'),
                              color: theme.colorScheme.primary,
                            )
                          : null,
                    ),
                  ),
                DropdownMenuItem(
                  value: _otherId,
                  child: Text(l10n.supplierOther),
                ),
              ],
              onChanged: (id) {
                if (id != null) _selectSupplier(id);
              },
            ),
            if (known == null) ...[
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('supplier.name'),
                controller: _name,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: l10n.supplierOtherName,
                  counterText: '',
                ),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l10n.supplierOtherNameRequired
                    : null,
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('supplier.account'),
              controller: _account,
              maxLength: 40,
              decoration: InputDecoration(
                labelText: l10n.supplierAccount,
                helperText: known?.accountDigits == null
                    ? l10n.supplierAccountHelper
                    : l10n.supplierAccountDigits(known!.accountDigits!),
                helperMaxLines: 2,
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('supplier.link'),
              controller: _link,
              maxLength: 300,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: l10n.supplierLink,
                helperText: known == null
                    ? l10n.supplierLinkHelper
                    : l10n.supplierLinkHelperKnown,
                helperMaxLines: 3,
                counterText: '',
              ),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return null;
                return SupplierChannel.custom(text) == null
                    ? l10n.supplierLinkInvalid
                    : null;
              },
            ),
            const SizedBox(height: 24),
            Text(l10n.supplierWindow, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              l10n.supplierWindowText(_window),
              key: const Key('supplier.windowText'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _dayPicker(
                    // A new supplier resets both pickers.
                    key: Key('supplier.from.$_supplierId'),
                    label: l10n.supplierWindowFrom,
                    value: _window.fromDay,
                    onChanged: (day) => setState(
                      () => _window = _window.copyWith(fromDay: day),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _dayPicker(
                    key: Key('supplier.to.$_supplierId'),
                    label: l10n.supplierWindowTo,
                    value: _window.toDay,
                    onChanged: (day) =>
                        setState(() => _window = _window.copyWith(toDay: day)),
                  ),
                ),
              ],
            ),
            if (known != null) ...[
              const SizedBox(height: 24),
              Text(
                l10n.supplierDirectoryNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
