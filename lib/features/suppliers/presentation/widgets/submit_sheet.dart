import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/suppliers/data/submit_actions.dart';
import 'package:pay_rent/features/suppliers/domain/submission_rules.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';
import 'package:pay_rent/features/suppliers/presentation/supplier_labels.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// The send sheet: the account number and the reading to copy, and the
/// supplier's channels. Tapping a channel copies the account number (or
/// the reading, when there is no account) and opens the channel; the user
/// pastes and sends it there.
///
/// Returns the channel the user opened, or `null`.
Future<ChannelKind?> showSubmitSheet(
  BuildContext context, {
  required Meter meter,
  required Reading reading,
  required String supplierName,
  required List<SupplierChannel> channels,
}) => showModalBottomSheet<ChannelKind>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => _SubmitSheet(
    meter: meter,
    reading: reading,
    supplierName: supplierName,
    channels: channels,
  ),
);

class _SubmitSheet extends ConsumerWidget {
  const new({
    required this.meter,
    required this.reading,
    required this.supplierName,
    required this.channels,
  });

  final Meter meter;
  final Reading reading;
  final String supplierName;
  final List<SupplierChannel> channels;

  Future<void> _copy(BuildContext context, WidgetRef ref, String text) async {
    await ref.read(submitActionsProvider).copy(text);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.supplierCopied(text))),
      );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    SupplierChannel channel,
  ) async {
    final actions = ref.read(submitActionsProvider);
    final account = meter.supplier?.account;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    // Bots and forms ask for the account first; phone lines need nothing.
    if (channel.kind != ChannelKind.phone) {
      await actions.copy(account ?? submittedValue(reading.value));
    }
    final opened = await actions.open(channel.uri);
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.supplierOpenFailed)));
      return;
    }
    if (context.mounted) Navigator.of(context).pop(channel.kind);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final account = meter.supplier?.account;
    final values = [
      (
        reading.valueNight == null ? l10n.readingValue : l10n.readingValueDay,
        submittedValue(reading.value),
      ),
      if (reading.valueNight case final night?)
        (l10n.readingValueNight, submittedValue(night)),
    ];

    Widget copyTile(Key key, String label, String value) => ListTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(
        value,
        style: theme.textTheme.titleLarge?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      trailing: IconButton(
        tooltip: l10n.supplierCopy,
        icon: const Icon(Symbols.content_copy_rounded),
        onPressed: () => unawaited(_copy(context, ref, value)),
      ),
      onTap: () => unawaited(_copy(context, ref, value)),
    );

    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        children: [
          Text(
            l10n.supplierSubmitTitle(supplierName),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            account == null
                ? l10n.supplierSubmitHintNoAccount
                : l10n.supplierSubmitHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          if (account != null)
            copyTile(
              const Key('submit.account'),
              l10n.supplierAccount,
              account,
            ),
          for (final (i, (label, value)) in values.indexed)
            copyTile(
              Key('submit.value.$i'),
              '$label, ${l10n.unitLabel(meter.unit)}',
              value,
            ),
          const Divider(height: 24),
          if (channels.isEmpty)
            Text(l10n.supplierNoChannels, style: theme.textTheme.bodyMedium),
          for (final (i, channel) in channels.indexed)
            ListTile(
              key: Key('submit.channel.$i'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(channelIcon(channel.kind)),
              title: Text(l10n.channelName(channel.kind)),
              subtitle: Text(channelTarget(channel)),
              trailing: const Icon(Symbols.open_in_new_rounded),
              onTap: () => unawaited(_open(context, ref, channel)),
            ),
        ],
      ),
    );
  }
}
