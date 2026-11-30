import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/numbers/decimal_input.dart';
import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_scheme.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/domain/meter_validation.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/onboarding/presentation/onboarding_providers.dart';
import 'package:pay_rent/features/properties/presentation/property_form.dart';
import 'package:pay_rent/features/welcome/data/welcome_store.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Meter types offered in the wizard; heat meters are added later from the
/// Meters tab.
const List<MeterType> _offeredTypes = [
  MeterType.coldWater,
  MeterType.hotWater,
  MeterType.electricity,
  MeterType.gas,
];

/// First-run wizard: the place, then its meters with today's readings.
///
/// Tariffs and reminders join as further steps in later releases.
class OnboardingScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _stepCount = 2;

  final _placeKey = GlobalKey<FormState>();
  final _metersKey = GlobalKey<FormState>();
  final _place = PropertyFormController();
  final Map<MeterType, _MeterChoice> _meters = {
    for (final type in _offeredTypes) type: _MeterChoice(type),
  };

  var _step = 0;
  var _saving = false;

  @override
  void dispose() {
    _place.dispose();
    for (final choice in _meters.values) {
      choice.dispose();
    }
    super.dispose();
  }

  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _next() async {
    if (_step == 0) {
      if (_placeKey.currentState!.validate()) setState(() => _step = 1);
      return;
    }
    if (_saving || !_metersKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final today = ref.read(clockProvider).now().toCalendarDate();
    try {
      await ref.read(setUpPropertyProvider).call(_place.toDraft(), [
        for (final choice in _meters.values)
          if (choice.selected) choice.toDraft(today),
      ]);
      await ref.read(welcomeStoreProvider).markDone();
      if (mounted) context.go(AppRoutes.meters);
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
    final isLast = _step == _stepCount - 1;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.onboardingStep(_step + 1, _stepCount)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: (_step + 1) / _stepCount),
          ),
        ),
        body: IndexedStack(
          index: _step,
          children: [
            Form(
              key: _placeKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.onboardingPlaceTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.onboardingPlaceBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  PropertyFormFields(controller: _place),
                ],
              ),
            ),
            Form(
              key: _metersKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.onboardingMetersTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.onboardingMetersBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  for (final choice in _meters.values) ...[
                    _MeterChoiceCard(
                      choice: choice,
                      onChanged: () => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                TextButton(
                  key: const Key('onboarding.back'),
                  onPressed: _saving ? null : _back,
                  child: Text(_step == 0 ? l10n.cancel : l10n.back),
                ),
                const Spacer(),
                FilledButton(
                  key: const Key('onboarding.next'),
                  onPressed: _saving ? null : _next,
                  child: Text(isLast ? l10n.done : l10n.next),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Whether the user has a meter of [type], and what it shows today.
class _MeterChoice {
  new(this.type);

  final MeterType type;
  bool selected = false;
  MeterScheme scheme = MeterScheme.single;
  final day = TextEditingController();
  final night = TextEditingController();

  /// Call only after the form validated.
  MeterDraft toDraft(DateTime today) =>
      MeterDraft.defaultsFor(
        // Replaced with the new property's id by SetUpProperty.
        propertyId: '',
        type: type,
        installedAt: today,
        initialValue: parseDecimalInput(day.text),
      ).copyWith(
        scheme: scheme,
        initialValueNight: scheme == MeterScheme.dayNight
            ? parseDecimalInput(night.text)
            : null,
      );

  void dispose() {
    day.dispose();
    night.dispose();
  }
}

class _MeterChoiceCard extends StatelessWidget {
  const new({required this.choice, required this.onChanged});

  final _MeterChoice choice;
  final VoidCallback onChanged;

  String? _validate(BuildContext context, String? text) {
    final l10n = context.l10n;
    final value = parseDecimalInput(text ?? '');
    if (value == null) return l10n.numberInvalid;
    final type = choice.type;
    final error = validateReading(
      value,
      digits: type.digits,
      fractionDigits: type.fractionDigits,
    );
    return error == null
        ? null
        : l10n.readingErrorMessage(
            error,
            digits: type.digits,
            fractionDigits: type.fractionDigits,
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final type = choice.type;
    final unit = l10n.unitLabel(type.unit);
    final dayNight = choice.scheme == MeterScheme.dayNight;

    Widget readingField(String key, TextEditingController c, String label) =>
        TextFormField(
          key: Key('onboarding.${type.name}.$key'),
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [decimalInputFormatter],
          decoration: InputDecoration(labelText: label, suffixText: unit),
          validator: (text) => _validate(context, text),
        );

    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          CheckboxListTile(
            key: Key('onboarding.${type.name}'),
            value: choice.selected,
            onChanged: (value) {
              choice.selected = value ?? false;
              onChanged();
            },
            secondary: UtilityIcon(type),
            title: Text(l10n.meterTypeName(type)),
          ),
          if (choice.selected)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (type.supportsZones) ...[
                    SegmentedButton<MeterScheme>(
                      segments: [
                        for (final scheme in MeterScheme.values)
                          ButtonSegment(
                            value: scheme,
                            label: Text(
                              l10n.meterSchemeName(scheme),
                              key: Key(
                                'onboarding.${type.name}.${scheme.name}',
                              ),
                            ),
                          ),
                      ],
                      selected: {choice.scheme},
                      onSelectionChanged: (selection) {
                        choice.scheme = selection.single;
                        onChanged();
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  readingField(
                    'day',
                    choice.day,
                    dayNight ? l10n.meterReadingDay : l10n.meterReadingNow,
                  ),
                  if (dayNight) ...[
                    const SizedBox(height: 16),
                    readingField('night', choice.night, l10n.meterReadingNight),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
