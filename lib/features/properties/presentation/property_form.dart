import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/features/properties/data/address_locator.dart';
import 'package:pay_rent/features/properties/domain/found_address.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/property_validation.dart';
import 'package:pay_rent/features/properties/domain/region_pack.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/properties/presentation/address_map_screen.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Editable state of the property fields, shared by the first-run wizard
/// and the property screen.
class PropertyFormController extends ChangeNotifier {
  new([Property? initial])
    : name = TextEditingController(text: initial?.name ?? ''),
      address = TextEditingController(text: initial?.address ?? ''),
      area = TextEditingController(text: initial?.areaM2?.toString() ?? ''),
      residents = TextEditingController(
        text: (initial?.residents ?? 1).toString(),
      ),
      _role = initial?.role ?? PropertyRole.own,
      _region = initial?.region,
      _city = initial?.city,
      isNew = initial == null,
      _currency = initial?.currency ?? MoneyFormat.activeCurrency;

  final TextEditingController name;
  final TextEditingController address;
  final TextEditingController area;
  final TextEditingController residents;

  /// The property is being created: its currency can still be chosen.
  /// Amounts are not converted, so it is fixed once the property exists.
  final bool isNew;

  String _currency;
  String get currency => _currency;
  set currency(String value) {
    if (value == _currency) return;
    _currency = value;
    // Regions belong to the Ukrainian pack.
    if (!RegionPack.forCurrency(value).hasRegions) {
      _region = null;
      _city = null;
    }
    notifyListeners();
  }

  PropertyRole _role;
  PropertyRole get role => _role;
  set role(PropertyRole value) {
    if (value == _role) return;
    _role = value;
    notifyListeners();
  }

  UaRegion? _region;
  UaRegion? get region => _region;

  /// A region picked by hand drops the city found on the map, which may
  /// lie elsewhere.
  set region(UaRegion? value) {
    if (value == _region) return;
    _region = value;
    _city = null;
    notifyListeners();
  }

  String? _city;
  String? get city => _city;

  bool _finding = false;

  /// An address lookup is running.
  bool get finding => _finding;
  set finding(bool value) {
    if (value == _finding) return;
    _finding = value;
    notifyListeners();
  }

  /// Fills the fields from a lookup. The address line is replaced only
  /// when something was found for it, and keeps at most
  /// [PropertyLimits.maxAddressLength] characters.
  void applyFound(FoundAddress found) {
    final line = found.line;
    if (line.isNotEmpty) {
      final text = line.length > PropertyLimits.maxAddressLength
          ? line.substring(0, PropertyLimits.maxAddressLength)
          : line;
      address.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    if (found.region != null) {
      _region = found.region;
      _city = found.city;
    } else if (found.city != null) {
      _city = found.city;
    }
    notifyListeners();
  }

  String? get _address {
    final text = address.text.trim();
    return text.isEmpty ? null : text;
  }

  /// Call only after the form validated.
  PropertyDraft toDraft() => PropertyDraft(
    name: name.text.trim(),
    role: role,
    address: _address,
    region: region,
    city: city,
    areaM2: parseDecimalInput(area.text),
    residents: int.parse(residents.text),
    currency: currency,
  );

  /// [property] with the edited fields. Call only after the form validated.
  Property applyTo(Property property) {
    final draft = toDraft();
    return property.copyWith(
      name: draft.name,
      role: draft.role,
      address: draft.address,
      region: draft.region,
      city: draft.city,
      areaM2: draft.areaM2,
      residents: draft.residents,
    );
  }

  @override
  void dispose() {
    name.dispose();
    address.dispose();
    area.dispose();
    residents.dispose();
    super.dispose();
  }
}

/// Name, address, region, area, residents and role. Place inside a
/// [Form].
class PropertyFormFields extends ConsumerWidget {
  const new({required this.controller, super.key});

  final PropertyFormController controller;

  /// Lets the user put a pin on their home, then fills the address and
  /// region from it.
  Future<void> _findOnMap(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final point = await Navigator.of(context).push<GeoPoint>(
      MaterialPageRoute(builder: (_) => const AddressMapScreen()),
    );
    if (point == null) return;
    controller.finding = true;
    final found = await ref.read(addressLocatorProvider).addressAt(point);
    controller.finding = false;
    messenger.hideCurrentSnackBar();
    if (found == null || found.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.addressNotFound)));
      return;
    }
    controller.applyFound(found);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          found.line.isEmpty ? l10n.addressRegionOnly : l10n.addressFound,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: const Key('property.name'),
          controller: controller.name,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          maxLength: PropertyLimits.maxNameLength,
          decoration: InputDecoration(
            labelText: l10n.propertyName,
            hintText: l10n.propertyNameHint,
            counterText: '',
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? l10n.propertyNameRequired : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('property.address'),
          controller: controller.address,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          maxLength: PropertyLimits.maxAddressLength,
          decoration: InputDecoration(
            labelText: l10n.propertyAddress,
            helperText: l10n.optional,
            counterText: '',
          ),
        ),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('property.findAddress'),
              onPressed: controller.finding
                  ? null
                  : () => _findOnMap(context, ref),
              icon: controller.finding
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Symbols.location_on_rounded),
              label: Text(l10n.propertyFindAddress),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => DropdownButtonFormField<String>(
            key: ValueKey(('property.currency', controller.currency)),
            initialValue: controller.currency,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.propertyCurrency,
              helperText: controller.isNew
                  ? l10n.propertyCurrencyHelper
                  : l10n.propertyCurrencyFixed,
              helperMaxLines: 2,
            ),
            items: [
              for (final code in RegionPack.currencies)
                DropdownMenuItem(value: code, child: Text(_currencyName(code))),
            ],
            onChanged: controller.isNew
                ? (code) {
                    if (code != null) controller.currency = code;
                  }
                : null,
          ),
        ),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) =>
              !RegionPack.forCurrency(controller.currency).hasRegions
              ? const SizedBox.shrink()
              : KeyedSubtree(
                  key: const Key('property.region'),
                  child: DropdownButtonFormField<UaRegion?>(
                    // Rebuilt when a lookup sets the region.
                    key: ValueKey(('property.region', controller.region)),
                    initialValue: controller.region,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.propertyRegion,
                      helperText: l10n.propertyRegionHelper,
                      helperMaxLines: 2,
                    ),
                    items: [
                      DropdownMenuItem(child: Text(l10n.propertyRegionNone)),
                      for (final region in _sortedRegions(l10n.localeName))
                        DropdownMenuItem(
                          value: region,
                          child: Text(
                            region.nameIn(l10n.localeName),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (region) => controller.region = region,
                  ),
                ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                key: const Key('property.area'),
                controller: controller.area,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [decimalInputFormatter],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.propertyArea,
                  suffixText: l10n.unitSquareMeters,
                  helperText: l10n.propertyAreaHelper,
                  helperMaxLines: 2,
                ),
                validator: (value) => _validateArea(l10n, value ?? ''),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                key: const Key('property.residents'),
                controller: controller.residents,
                keyboardType: TextInputType.number,
                inputFormatters: [integerInputFormatter],
                decoration: InputDecoration(labelText: l10n.propertyResidents),
                validator: (value) {
                  final count = int.tryParse(value ?? '');
                  if (count == null ||
                      count < PropertyLimits.minResidents ||
                      count > PropertyLimits.maxResidents) {
                    return l10n.propertyResidentsInvalid(
                      PropertyLimits.minResidents,
                      PropertyLimits.maxResidents,
                    );
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(l10n.propertyRole, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => RadioGroup<PropertyRole>(
            groupValue: controller.role,
            onChanged: (role) {
              if (role != null) controller.role = role;
            },
            child: Column(
              children: [
                for (final role in PropertyRole.values)
                  RadioListTile<PropertyRole>(
                    key: Key('property.role.${role.name}'),
                    value: role,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.propertyRoleName(role)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// `UAH · ₴`: the code and the sign, the same in every language.
  static String _currencyName(String code) =>
      '$code · ${MoneyFormat('en', currency: code).symbol}';

  static List<UaRegion> _sortedRegions(String language) => [...UaRegion.values]
    ..sort((a, b) => compareCyrillic(a.nameIn(language), b.nameIn(language)));

  static String? _validateArea(AppLocalizations l10n, String text) {
    if (text.trim().isEmpty) return null;
    final area = parseDecimalInput(text);
    if (area == null) return l10n.numberInvalid;
    return switch (validateArea(area)) {
      null => null,
      AreaError.notPositive => l10n.propertyAreaNotPositive,
      AreaError.tooLarge => l10n.propertyAreaTooLarge,
      AreaError.tooPrecise => l10n.propertyAreaTooPrecise,
    };
  }
}

extension PropertyLabels on AppLocalizations {
  String propertyRoleName(PropertyRole role) => switch (role) {
    PropertyRole.own => propertyRoleOwn,
    PropertyRole.tenant => propertyRoleTenant,
    PropertyRole.landlord => propertyRoleLandlord,
  };
}
