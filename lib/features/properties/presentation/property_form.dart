import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/property_validation.dart';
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
      _role = initial?.role ?? PropertyRole.own;

  final TextEditingController name;
  final TextEditingController address;
  final TextEditingController area;
  final TextEditingController residents;

  PropertyRole _role;
  PropertyRole get role => _role;
  set role(PropertyRole value) {
    if (value == _role) return;
    _role = value;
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
    areaM2: parseDecimalInput(area.text),
    residents: int.parse(residents.text),
  );

  /// [property] with the edited fields. Call only after the form validated.
  Property applyTo(Property property) {
    final draft = toDraft();
    return property.copyWith(
      name: draft.name,
      role: draft.role,
      address: draft.address,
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

/// Name, address, area, residents and role. Place inside a [Form].
class PropertyFormFields extends StatelessWidget {
  const new({required this.controller, super.key});

  final PropertyFormController controller;

  @override
  Widget build(BuildContext context) {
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
