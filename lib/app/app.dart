import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_router.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/app/theme/night_design.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/features/app_lock/presentation/app_lock_gate.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/experiments/presentation/experiment_providers.dart';
import 'package:pay_rent/features/ocr/presentation/sample_upload_starter.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/reminders/presentation/reminder_sync.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/presentation/language_notice_host.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/features/sync/presentation/sync_starter.dart';
import 'package:pay_rent/l10n/l10n.dart';

class PayRentApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<PayRentApp> createState() => _PayRentAppState();
}

class _PayRentAppState extends ConsumerState<PayRentApp> {
  UiDesign? _shownDesign;

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final design = ref.watch(
      designControllerProvider.select((state) => state.design),
    );
    final fresh = design == UiDesign.fresh;
    // Money is shown in the property's currency everywhere; the property
    // changing rebuilds this and, with it, every screen below.
    MoneyFormat.activeCurrency =
        ref.watch(currentPropertyProvider).value?.currency ??
        MoneyFormat.activeCurrency;
    final night = ref.watch(nightDesignProvider);
    // The two designs' themes can't be blended (their text styles differ in
    // structure), so a design switch applies at once; light and dark still
    // cross-fade.
    final designChanged = _shownDesign != null && _shownDesign != design;
    _shownDesign = design;
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      // "Night" is dark only: the light/dark setting doesn't apply to it.
      theme: night
          ? AppTheme.night(NightTokens.zakat)
          : fresh
          ? AppTheme.freshLight
          : AppTheme.light,
      darkTheme: night
          ? AppTheme.night(NightTokens.zakat)
          : fresh
          ? AppTheme.freshDark
          : AppTheme.dark,
      themeAnimationDuration: designChanged
          ? Duration.zero
          : kThemeAnimationDuration,
      themeMode: night
          ? ThemeMode.dark
          : switch (themeMode) {
              AppThemeMode.system => ThemeMode.system,
              AppThemeMode.light => ThemeMode.light,
              AppThemeMode.dark => ThemeMode.dark,
            },
      locale: language == null ? null : Locale(language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => LanguageNoticeHost(
        child: AppLockGate(
          child: ReminderSync(
            child: SampleUploadStarter(
              child: SyncStarter(child: child ?? const SizedBox.shrink()),
            ),
          ),
        ),
      ),
    );
  }
}
