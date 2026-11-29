import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/l10n/gen/app_localizations.dart';

export 'package:pay_rent/l10n/gen/app_localizations.dart';

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
