import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_router.dart';
import 'package:pay_rent/app/theme/app_theme.dart';
import 'package:pay_rent/features/app_lock/presentation/app_lock_gate.dart';
import 'package:pay_rent/features/ocr/presentation/sample_upload_starter.dart';
import 'package:pay_rent/features/reminders/presentation/reminder_sync.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/l10n/l10n.dart';

class PayRentApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (themeMode) {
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
      builder: (context, child) => AppLockGate(
        child: ReminderSync(
          child: SampleUploadStarter(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
