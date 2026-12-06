import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/utility_colors.dart';
import 'package:pay_rent/core/motion/state_switcher.dart';
import 'package:pay_rent/core/widgets/photo_viewer.dart';
import 'package:pay_rent/core/widgets/skeleton.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/meters/presentation/meter_type_style.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/meters/presentation/widgets/meter_drum.dart';
import 'package:pay_rent/features/meters/presentation/widgets/utility_icon.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/readings/presentation/reading_labels.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/features/readings/presentation/widgets/usage_chart.dart';
import 'package:pay_rent/features/suppliers/presentation/widgets/supplier_card.dart';
import 'package:pay_rent/l10n/l10n.dart';

enum _MenuAction { edit, replace }

/// A meter: its current reading, consumption chart and reading history.
class MeterDetailScreen extends ConsumerWidget {
  const new({required this.meterId, super.key});

  final String meterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final meter = ref.watch(meterProvider(meterId));
    final usage = ref.watch(meterUsageProvider(meterId));
    final previousMeter = ref.watch(replacedMeterProvider(meterId)).value;

    return StateSwitcher(
      state: meter.hasValue && usage.hasValue,
      child: switch ((meter, usage)) {
        (AsyncData(value: final m?), AsyncData(value: final history)) =>
          Scaffold(
            appBar: AppBar(
              title: Text(l10n.meterTypeName(m.type)),
              actions: [
                PopupMenuButton<_MenuAction>(
                  key: const Key('meterDetail.menu'),
                  onSelected: (action) => switch (action) {
                    _MenuAction.edit => context.push(AppRoutes.meterEdit(m.id)),
                    _MenuAction.replace => context.push(
                      AppRoutes.meterReplace(m.id),
                    ),
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      key: const Key('meterDetail.edit'),
                      value: _MenuAction.edit,
                      child: Text(l10n.meterEditTitle),
                    ),
                    if (!m.isReplaced)
                      PopupMenuItem(
                        key: const Key('meterDetail.replace'),
                        value: _MenuAction.replace,
                        child: Text(l10n.meterReplace),
                      ),
                  ],
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                _CurrentReadingCard(meter: m, history: history),
                const SizedBox(height: 16),
                if (!m.isReplaced) ...[
                  FilledButton.icon(
                    key: const Key('meterDetail.scan'),
                    onPressed: () =>
                        context.push(AppRoutes.readingNew(m.id, scan: true)),
                    icon: const Icon(Symbols.document_scanner_rounded),
                    label: Text(l10n.scanMeter),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('meterDetail.addReading'),
                    onPressed: () => context.push(AppRoutes.readingNew(m.id)),
                    icon: const Icon(Symbols.edit_rounded),
                    label: Text(l10n.readingAdd),
                  ),
                ],
                const SizedBox(height: 16),
                SupplierCard(meter: m),
                if (history.length >= 2) ...[
                  const SizedBox(height: 24),
                  _SectionTitle(l10n.meterUsageTitle),
                  const SizedBox(height: 8),
                  UsageChart(
                    history: history,
                    color: m.type
                        .palette(Theme.of(context).extension<UtilityColors>()!)
                        .accent,
                  ),
                ],
                const SizedBox(height: 24),
                _SectionTitle(l10n.meterHistoryTitle),
                const SizedBox(height: 8),
                for (final item in history.reversed)
                  _ReadingRow(meter: m, usage: item),
                _StartRow(meter: m),
                if (previousMeter != null) ...[
                  const SizedBox(height: 16),
                  ListTile(
                    key: const Key('meterDetail.previousMeter'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Symbols.history_rounded),
                    title: Text(l10n.meterPrevious),
                    subtitle: previousMeter.serial == null
                        ? null
                        : Text(l10n.meterSerialShort(previousMeter.serial!)),
                    trailing: const Icon(Symbols.chevron_right_rounded),
                    onTap: () =>
                        context.push(AppRoutes.meterDetail(previousMeter.id)),
                  ),
                ],
              ],
            ),
          ),
        (AsyncError(), _) || (_, AsyncError()) => Scaffold(
          appBar: AppBar(),
          body: Center(child: Text(l10n.errorGeneric)),
        ),
        _ => Scaffold(
          appBar: AppBar(),
          body: const SkeletonList(header: true, itemCount: 4, itemHeight: 56),
        ),
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium);
}

class _CurrentReadingCard extends StatelessWidget {
  const new({required this.meter, required this.history});

  final Meter meter;
  final List<ReadingUsage> history;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final latest = history.lastOrNull?.reading;
    final value = latest?.value ?? meter.initialValue;
    final night = latest == null ? meter.initialValueNight : latest.valueNight;
    final date = DateFormat.yMMMd(locale)
        .format(latest?.takenAt ?? meter.installedAt);
    final unit = l10n.unitLabel(meter.unit);
    final subtitle = [
      if (meter.type.supportsZones) l10n.meterSchemeName(meter.latestScheme),
      if (meter.serial case final serial?) l10n.meterSerialShort(serial),
    ].join(' · ');

    Widget drum(Decimal v, String label, {bool hero = false}) => Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.labelMedium)),
        MeterHero(
          tag: hero ? MeterHero.drumTag(meter.id) : null,
          child: MeterDrum(
            value: v,
            digits: meter.digits,
            fractionDigits: meter.fractionDigits,
            semanticLabel: '$label: $v $unit',
          ),
        ),
        const SizedBox(width: 8),
        Text(unit, style: theme.textTheme.labelMedium),
      ],
    );

    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                MeterHero(
                  tag: MeterHero.iconTag(meter.id),
                  child: UtilityIcon(meter.type),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        latest == null
                            ? l10n.meterStartedOn(date)
                            : l10n.meterLastReadOn(date),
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
              ],
            ),
            const SizedBox(height: 16),
            if (night == null)
              drum(value, l10n.readingValue, hero: true)
            else ...[
              drum(value, l10n.readingValueDay, hero: true),
              const SizedBox(height: 8),
              drum(night, l10n.readingValueNight),
            ],
            if (meter.isReplaced) ...[
              const SizedBox(height: 12),
              Text(
                key: const Key('meterDetail.replaced'),
                l10n.meterReplacedNote,
                style: theme.textTheme.bodyMedium?.copyWith(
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

/// A history entry: date, source, consumption and the reading.
class _ReadingRow extends StatelessWidget {
  const new({required this.meter, required this.usage});

  final Meter meter;
  final ReadingUsage usage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reading = usage.reading;
    final usageText = [
      l10n.usageWithUnit(usage.usage, meter.unit),
      if (usage.usageNight case final night?)
        l10n.usageWithUnit(night, meter.unit),
    ].join(' / ');
    final summary = '$usageText · ${l10n.readingSourceName(reading.source)}';
    return InkWell(
      key: Key('meterDetail.reading.${reading.id}'),
      borderRadius: BorderRadius.circular(12),
      onTap: meter.isReplaced
          ? null
          : () => context.push(AppRoutes.readingEdit(meter.id, reading.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMMMd(l10n.localeName).format(reading.takenAt),
                    style: theme.textTheme.bodyLarge,
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          summary,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (reading.photoId != null) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Symbols.photo_camera_rounded,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                          semanticLabel: l10n.readingPhoto,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MeterDrum(
                  value: reading.value,
                  digits: meter.digits,
                  fractionDigits: meter.fractionDigits,
                  size: MeterDrumSize.sm,
                ),
                if (reading.valueNight case final night?) ...[
                  const SizedBox(height: 4),
                  MeterDrum(
                    value: night,
                    digits: meter.digits,
                    fractionDigits: meter.fractionDigits,
                    size: MeterDrumSize.sm,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The meter's starting values, the first point of its history, with the
/// photo that proves them if there is one.
class _StartRow extends ConsumerWidget {
  const new({required this.meter});

  final Meter meter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final photoPath = switch (meter.initialPhotoId) {
      null => null,
      final id => ref.watch(photoPathProvider(id)).value,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.yMMMd(l10n.localeName).format(meter.installedAt),
                  style: theme.textTheme.bodyLarge,
                ),
                Text(
                  l10n.meterInitialReading,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (photoPath != null) ...[
            PhotoThumbnail(
              key: const Key('meter.start.photo'),
              path: photoPath,
              size: 40,
              semanticLabel: l10n.meterInitialPhoto,
            ),
            const SizedBox(width: 12),
          ],
          MeterDrum(
            value: meter.initialValue,
            digits: meter.digits,
            fractionDigits: meter.fractionDigits,
            size: MeterDrumSize.sm,
          ),
        ],
      ),
    );
  }
}
