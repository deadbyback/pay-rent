import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/theme/night_tokens.dart';
import 'package:pay_rent/core/widgets/night/night_option_row.dart';
import 'package:pay_rent/features/export/presentation/export_providers.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/presentation/language_names.dart';
import 'package:pay_rent/features/settings/presentation/settings_controllers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Language of the app and of the bill that is sent, both applied at once.
///
/// The language never changes the currency or the tariffs: those belong to
/// the place.
class LanguageScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final languages = ref.watch(languagePolicyProvider).visible;
    final app = ref.watch(languageControllerProvider);
    final receipt = ref.watch(exportLanguageControllerProvider);
    final hidden = ref.watch(languagePolicyProvider).hidden;
    final receiptShown = receipt != null && !hidden.contains(receipt)
        ? receipt
        : null;

    Widget group(String label, List<Widget> rows, {String? hint}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: NightTokens.text),
            ),
          ),
        ),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          row,
        ],
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              hint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: NightTokens.textMuted),
            ),
          ),
      ],
    );

    String? note(AppLanguage language) =>
        language.isProofread ? null : l10n.languageProofreading;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsLanguage)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          group(l10n.languageAppGroup, [
            NightOptionRow(
              key: const Key('language.app.system'),
              title: l10n.languageSystem,
              selected: app == null,
              position: 1,
              count: languages.length + 1,
              onTap: () =>
                  ref.read(languageControllerProvider.notifier).select(null),
            ),
            for (final (i, language) in languages.indexed)
              NightOptionRow(
                key: Key('language.app.${language.code}'),
                title: language.nativeName,
                subtitle: note(language),
                selected: app == language,
                position: i + 2,
                count: languages.length + 1,
                onTap: () => ref
                    .read(languageControllerProvider.notifier)
                    .select(language),
              ),
          ]),
          const SizedBox(height: 16),
          group(l10n.languageReceiptGroup, [
            NightOptionRow(
              key: const Key('language.receipt.app'),
              title: l10n.languageAsInApp,
              selected: receiptShown == null,
              position: 1,
              count: languages.length + 1,
              onTap: () => ref
                  .read(exportLanguageControllerProvider.notifier)
                  .select(null),
            ),
            for (final (i, language) in languages.indexed)
              NightOptionRow(
                key: Key('language.receipt.${language.code}'),
                title: language.nativeName,
                subtitle: note(language),
                selected: receiptShown == language,
                position: i + 2,
                count: languages.length + 1,
                onTap: () => ref
                    .read(exportLanguageControllerProvider.notifier)
                    .select(language),
              ),
          ], hint: l10n.languageReceiptHint),
        ],
      ),
    );
  }
}
