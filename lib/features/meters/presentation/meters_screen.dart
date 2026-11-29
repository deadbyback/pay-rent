import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

class MetersScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final property = ref.watch(currentPropertyProvider);
    final meters = ref.watch(currentMetersProvider);
    final hasProperty = property.value != null;
    final hasMeters = meters.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMeters)),
      floatingActionButton: hasMeters
          ? FloatingActionButton.extended(
              key: const Key('meters.add'),
              onPressed: () => context.push(AppRoutes.meterNew),
              icon: const Icon(Symbols.add_rounded),
              label: Text(l10n.meterAdd),
            )
          : null,
      body: switch ((property, meters)) {
        (AsyncError(), _) || (_, AsyncError()) => EmptyState(
          icon: Symbols.error_rounded,
          title: l10n.errorGeneric,
        ),
        (AsyncData(value: null), _) => EmptyState(
          icon: Symbols.home_rounded,
          title: l10n.monthEmptyTitle,
          message: l10n.metersNoPlaceBody,
          action: FilledButton.icon(
            onPressed: () => context.push(AppRoutes.onboarding),
            icon: const Icon(Symbols.add_home_rounded),
            label: Text(l10n.propertyAdd),
          ),
        ),
        (_, AsyncData(value: final list)) when hasProperty && list.isEmpty =>
          EmptyState(
            icon: Symbols.speed_rounded,
            title: l10n.metersEmptyTitle,
            message: l10n.metersEmptyBody,
            action: FilledButton.icon(
              key: const Key('meters.addFirst'),
              onPressed: () => context.push(AppRoutes.meterNew),
              icon: const Icon(Symbols.add_rounded),
              label: Text(l10n.meterAdd),
            ),
          ),
        (_, AsyncData(value: final list)) => ListView.separated(
          // Leaves room for the FAB under the last card.
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => MeterTile(meter: list[index]),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

/// A meter in the Meters list: type, serial and its starting reading.
class MeterTile extends StatelessWidget {
  const new({required this.meter, super.key});

  final Meter meter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = meter.latestScheme;
    final unit = l10n.unitLabel(meter.unit);
    final subtitle = [
      if (meter.type.supportsZones) l10n.meterSchemeName(scheme),
      if (meter.serial case final serial?) l10n.meterSerialShort(serial),
    ].join(' · ');

    Widget drum(String label, Decimal value) => Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        MeterDrum(
          value: value,
          digits: meter.digits,
          fractionDigits: meter.fractionDigits,
          size: MeterDrumSize.sm,
          semanticLabel: '$label: $value $unit',
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: Text(unit, style: theme.textTheme.labelMedium),
        ),
      ],
    );

    final night = meter.initialValueNight;
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('meters.tile.${meter.id}'),
        onTap: () => context.push(AppRoutes.meterEdit(meter.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  UtilityIcon(meter.type),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.meterTypeName(meter.type),
                          style: theme.textTheme.titleMedium,
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    Symbols.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (night == null)
                drum(l10n.meterInitialReading, meter.initialValue)
              else ...[
                drum(l10n.meterInitialReadingDay, meter.initialValue),
                const SizedBox(height: 8),
                drum(l10n.meterInitialReadingNight, night),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
