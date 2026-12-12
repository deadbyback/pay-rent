import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/app/theme/night_design.dart';
import 'package:pay_rent/features/app_lock/presentation/app_lock_tile.dart';
import 'package:pay_rent/features/experiments/presentation/design_section.dart';
import 'package:pay_rent/features/feedback/presentation/diagnostics_section.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/features/sync/presentation/sync_providers.dart';
import 'package:pay_rent/features/updates/presentation/update_section.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// The More tab. Backup joins it later in stage 1.
class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = ref.watch(languageControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    // "Night" is dark only and has no design test.
    final night = ref.watch(nightDesignProvider);
    final property = ref.watch(currentPropertyProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            key: const Key('settings.property'),
            leading: const Icon(Symbols.home_rounded),
            title: Text(l10n.propertyTitle),
            subtitle: Text(property?.name ?? l10n.propertyNotSet),
            onTap: () => context.push(
              property == null ? AppRoutes.onboarding : AppRoutes.property,
            ),
          ),
          ListTile(
            key: const Key('settings.tariffs'),
            leading: const Icon(Symbols.receipt_long_rounded),
            title: Text(l10n.tariffsTitle),
            subtitle: Text(l10n.tariffsSubtitle),
            onTap: () => context.push(AppRoutes.tariffs),
          ),
          ListTile(
            key: const Key('settings.reminders'),
            leading: const Icon(Symbols.notifications_rounded),
            title: Text(l10n.remindersTitle),
            subtitle: Text(l10n.remindersSubtitle),
            onTap: () => context.push(AppRoutes.reminders),
          ),
          ListTile(
            key: const Key('settings.backup'),
            leading: const Icon(Symbols.backup_rounded),
            title: Text(l10n.backupTitle),
            subtitle: Text(l10n.backupSubtitle),
            onTap: () => context.push(AppRoutes.backup),
          ),
          if (ref.watch(syncAvailableProvider))
            ListTile(
              key: const Key('settings.account'),
              leading: const Icon(Symbols.cloud_sync_rounded),
              title: Text(l10n.syncTitle),
              subtitle: Text(l10n.syncSubtitle),
              onTap: () => context.push(AppRoutes.account),
            ),
          const Divider(),
          ListTile(
            key: const Key('settings.language'),
            leading: const Icon(Symbols.language_rounded),
            title: Text(l10n.settingsLanguage),
            subtitle: Text(language?.nativeName ?? l10n.languageSystem),
            onTap: () => _pickLanguage(context, ref, language),
          ),
          if (!night) ...[
            ListTile(
              leading: const Icon(Symbols.contrast_rounded),
              title: Text(l10n.settingsTheme),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<AppThemeMode>(
                // Three segments share a phone-wide row: the check mark would
                // push longer labels ("Системная") onto a second line.
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: AppThemeMode.system,
                    label: Text(l10n.themeSystem),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    label: Text(l10n.themeLight),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    label: Text(l10n.themeDark),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) => ref
                    .read(themeModeControllerProvider.notifier)
                    .select(selection.single),
              ),
            ),
            const SizedBox(height: 8),
            const DesignSection(),
          ],
          const AppLockTile(),
          const Divider(),
          const DiagnosticsSection(),
          const UpdateSection(),
        ],
      ),
    );
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    AppLanguage? current,
  ) async {
    final l10n = context.l10n;
    // Wrapped so that "System default" (null) is distinguishable from a
    // dismissed sheet.
    final picked = await showModalBottomSheet<({AppLanguage? language})>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        // Scrolls: with five options the list is taller than a short
        // screen (a phone in landscape).
        child: SingleChildScrollView(
          child: RadioGroup<AppLanguage?>(
            groupValue: current,
            onChanged: (value) => Navigator.of(context).pop((language: value)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<AppLanguage?>(
                  value: null,
                  title: Text(l10n.languageSystem),
                ),
                for (final language in AppLanguage.values)
                  RadioListTile<AppLanguage?>(
                    value: language,
                    title: Text(language.nativeName),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null) return;
    await ref.read(languageControllerProvider.notifier).select(picked.language);
  }
}

extension AppLanguageNames on AppLanguage {
  /// Each language is shown in its own name, as is conventional.
  String get nativeName => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.uk => 'Українська',
    AppLanguage.ru => 'Русский',
    AppLanguage.pl => 'Polski',
  };
}
