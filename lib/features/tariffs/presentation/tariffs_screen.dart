import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/tariffs/data/catalog_update_store.dart';
import 'package:pay_rent/features/tariffs/domain/catalog_tariff.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/features/tariffs/domain/charge_presets.dart';
import 'package:pay_rent/features/tariffs/presentation/charge_labels.dart';
import 'package:pay_rent/features/tariffs/presentation/tariffs_providers.dart';
import 'package:pay_rent/features/tariffs/presentation/widgets/charge_icon.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Order of the charge groups, from docs/DESIGN.md.
const List<ChargeKind> _kindOrder = [
  ChargeKind.perUnit,
  ChargeKind.perCapacity,
  ChargeKind.perArea,
  ChargeKind.fixed,
  ChargeKind.perPerson,
];

/// Everything billed every month, grouped by how it is calculated, with
/// one-tap suggestions for what is still missing.
class TariffsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final property = ref.watch(currentPropertyProvider);
    final charges = ref.watch(chargesProvider);
    final presets = ref.watch(suggestedChargesProvider).value ?? const [];
    final meters = {
      for (final m in ref.watch(allMetersProvider).value ?? const <Meter>[])
        m.id: m,
    };
    final hasProperty = property.value != null;
    final updates =
        ref.watch(catalogUpdatesProvider).value ??
        const <String, List<CatalogRate>>{};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tariffsTitle)),
      floatingActionButton: hasProperty
          ? FloatingActionButton.extended(
              key: const Key('tariffs.add'),
              onPressed: () => context.push(AppRoutes.chargeNew()),
              icon: const Icon(Symbols.add_rounded),
              label: Text(l10n.chargeAdd),
            )
          : null,
      body: switch ((property, charges)) {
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
        (_, AsyncData(value: final list)) when hasProperty => ListView(
          // Leaves room for the FAB under the last item.
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          children: [
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: _Intro(
                  title: l10n.tariffsEmptyTitle,
                  body: l10n.tariffsEmptyBody,
                ),
              ),
            if (updates.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: _CatalogUpdatesCard(
                  updates: updates,
                  charges: list,
                  meters: meters,
                ),
              ),
            for (final kind in _kindOrder)
              if (list.where((c) => c.kind == kind).toList() case final group
                  when group.isNotEmpty) ...[
                _Header(l10n.chargeKindName(kind)),
                for (final charge in group)
                  ChargeTile(charge: charge, meter: meters[charge.meterId]),
              ],
            if (presets.isNotEmpty) ...[
              _Header(l10n.tariffsSuggested),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final preset in presets) _PresetChip(preset)],
                ),
              ),
            ],
          ],
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

/// Directory prices newer than what charges have, applied in one tap.
class _CatalogUpdatesCard extends ConsumerWidget {
  const new({
    required this.updates,
    required this.charges,
    required this.meters,
  });

  /// New rates by charge id.
  final Map<String, List<CatalogRate>> updates;
  final List<Charge> charges;
  final Map<String, Meter> meters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final money = MoneyFormat(l10n.localeName);
    final dates = DateFormat.yMMMd(l10n.localeName);
    return Card.filled(
      key: const Key('tariffs.catalogUpdates'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.catalogUpdatesTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.catalogUpdatesBody(updates.length)),
            const SizedBox(height: 8),
            for (final charge in charges)
              if (updates[charge.id]?.last case final rate?)
                Text(
                  l10n.catalogUpdateLine(
                    charge.title,
                    l10n.priceWithUnit(
                      money.formatPrice(rate.price),
                      charge.kind,
                      meter: meters[charge.meterId],
                    ),
                    dates.format(rate.validFrom),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: const Key('tariffs.catalogUpdates.dismiss'),
                  onPressed: () async {
                    final store = ref.read(catalogUpdateStoreProvider);
                    for (final MapEntry(:key, :value) in updates.entries) {
                      await store.dismiss(key, value);
                    }
                    ref.invalidate(catalogUpdatesProvider);
                  },
                  child: Text(l10n.catalogUpdatesDismiss),
                ),
                TextButton(
                  key: const Key('tariffs.catalogUpdates.apply'),
                  onPressed: () async {
                    final catalogCharges = await ref.read(
                      catalogChargesProvider.future,
                    );
                    for (final MapEntry(:key, :value) in updates.entries) {
                      await catalogCharges.apply(key, value);
                    }
                  },
                  child: Text(l10n.catalogUpdatesApply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const new({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          body,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const new(this.preset);

  final ChargePreset preset;

  @override
  Widget build(BuildContext context) => ActionChip(
    key: Key('tariffs.preset.${preset.id}'),
    avatar: const Icon(Symbols.add_rounded),
    label: Text(context.l10n.presetTitle(preset)),
    onPressed: () => context.push(AppRoutes.chargeNew(presetId: preset.id)),
  );
}

/// A charge in the list: title, current price and season.
class ChargeTile extends ConsumerWidget {
  const new({required this.charge, this.meter, super.key});

  final Charge charge;

  /// The meter of a per-unit charge.
  final Meter? meter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(clockProvider).now();
    final rate = charge.displayRate(today)!;
    final price = l10n.priceWithUnit(
      MoneyFormat(l10n.localeName).formatPrice(rate.price),
      charge.kind,
      meter: meter,
    );
    final since = l10n.chargeRateSince(
      DateFormat.yMMMd(l10n.localeName).format(rate.validFrom),
    );
    final capacity = switch (charge.annualCapacity) {
      final c? when charge.kind == ChargeKind.perCapacity =>
        '${formatDecimal(c, l10n.localeName)} ${l10n.unitCubicMetersPerYear}',
      _ => null,
    };
    return ListTile(
      key: Key('tariffs.charge.${charge.id}'),
      leading: ChargeIcon(kind: charge.kind, meter: meter),
      title: Text(charge.title),
      subtitle: Text(
        [
          price,
          ?capacity,
          since,
          ?l10n.seasonText(charge.activeMonths),
        ].join(' · '),
      ),
      trailing: const Icon(Symbols.chevron_right_rounded),
      onTap: () => context.push(AppRoutes.chargeEdit(charge.id)),
    );
  }
}
