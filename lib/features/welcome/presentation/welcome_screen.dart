import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/presentation/language_names.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/features/welcome/data/welcome_store.dart';
import 'package:pay_rent/features/welcome/presentation/widgets/welcome_intro.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// First screen on a fresh install: pick the language, then set up the
/// first place or restore a backup. Opens with the [WelcomeIntro].
class WelcomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // A place appeared (set up or restored): the welcome is done.
    ref.listen(currentPropertyProvider, (_, next) {
      if (next.value != null) {
        unawaited(ref.read(welcomeStoreProvider).markDone());
        context.go(AppRoutes.month);
      }
    });
    final chosen = ref.watch(languageControllerProvider);
    final shown =
        chosen ??
        AppLanguage.fromCode(Localizations.localeOf(context).languageCode);
    final property = ref.watch(currentPropertyProvider);
    if (property case AsyncData(value: != null)) {
      // An install from before the welcome screen: go straight in.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(ref.read(welcomeStoreProvider).markDone());
        if (context.mounted) context.go(AppRoutes.month);
      });
    }
    return Scaffold(
      body: WelcomeIntro(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: IntroLogoSlot()),
                    const SizedBox(height: 24),
                    IntroItem(
                      index: 0,
                      child: Text(
                        l10n.appTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    IntroItem(
                      index: 1,
                      child: Text(
                        l10n.welcomeTagline,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),
                    IntroItem(
                      index: 2,
                      child: Text(
                        l10n.settingsLanguage,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    IntroItem(
                      index: 2,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final language
                              in ref.watch(languagePolicyProvider).visible)
                            ChoiceChip(
                              key: Key('welcome.language.${language.code}'),
                              label: Text(language.nativeName),
                              selected: language == shown,
                              onSelected: (_) => ref
                                  .read(languageControllerProvider.notifier)
                                  .select(language),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),
                    IntroItem(
                      index: 3,
                      child: FilledButton.icon(
                        key: const Key('welcome.start'),
                        onPressed: () => context.push(AppRoutes.onboarding),
                        icon: const Icon(Symbols.add_home_rounded),
                        label: Text(l10n.propertyAdd),
                      ),
                    ),
                    const SizedBox(height: 8),
                    IntroItem(
                      index: 4,
                      child: TextButton(
                        key: const Key('welcome.restore'),
                        onPressed: () => context.push(AppRoutes.backup),
                        child: Text(l10n.backupRestoreTitle),
                      ),
                    ),
                    // Stage 3: sign-in and sign-up (including Google) go
                    // here, below the local start.
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
