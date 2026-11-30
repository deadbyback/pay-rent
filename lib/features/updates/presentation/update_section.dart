import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/updates/domain/app_update.dart';
import 'package:pay_rent/features/updates/presentation/update_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

/// The installed version and, in builds from GitHub Releases, the update
/// offer and the switch for update checks. Part of the More tab.
class UpdateSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final supported = ref.watch(updateChecksSupportedProvider);
    final update = ref.watch(availableUpdateProvider).value;
    final installed = ref.watch(installedVersionProvider).value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (update != null)
          ListTile(
            key: const Key('settings.update'),
            leading: const Icon(Symbols.system_update_rounded),
            title: Text(l10n.updateAvailableTitle),
            subtitle: Text(l10n.updateAvailableBody(update.version.toString())),
            trailing: FilledButton.tonal(
              onPressed: () => _download(context, update),
              child: Text(l10n.updateInstall),
            ),
          ),
        if (supported)
          SwitchListTile(
            key: const Key('settings.updateChecks'),
            secondary: const Icon(Symbols.update_rounded),
            title: Text(l10n.updateChecks),
            subtitle: Text(l10n.updateChecksSubtitle),
            value: ref.watch(updateChecksEnabledProvider),
            onChanged: (enabled) => ref
                .read(updateChecksEnabledProvider.notifier)
                .set(enabled: enabled),
          ),
        ListTile(
          key: const Key('settings.version'),
          leading: const Icon(Symbols.info_rounded),
          title: Text(l10n.settingsVersion),
          subtitle: Text(installed?.toString() ?? ''),
        ),
      ],
    );
  }

  /// Opens the APK in the browser, which downloads it; Android then offers
  /// to install it over the current version.
  Future<void> _download(BuildContext context, AppUpdate update) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.updateOpenFailed;
    final opened = await launchUrl(
      update.downloadUrl,
      mode: LaunchMode.externalApplication,
    );
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}
