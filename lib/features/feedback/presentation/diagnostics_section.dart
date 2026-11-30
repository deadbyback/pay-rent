import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/app/router/app_routes.dart';
import 'package:pay_rent/features/feedback/presentation/feedback_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// "Send feedback" and the crash-report switch on the More tab.
class DiagnosticsSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final configured = ref.watch(crashReporterProvider).configured;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          key: const Key('settings.feedback'),
          leading: const Icon(Symbols.feedback_rounded),
          title: Text(l10n.feedbackTitle),
          subtitle: Text(l10n.feedbackSubtitle),
          onTap: () => context.push(AppRoutes.feedback),
        ),
        if (configured)
          SwitchListTile(
            key: const Key('settings.crashReports'),
            secondary: const Icon(Symbols.bug_report_rounded),
            title: Text(l10n.crashReports),
            subtitle: Text(l10n.crashReportsSubtitle),
            value: ref.watch(crashReportsEnabledProvider),
            onChanged: (enabled) => ref
                .read(crashReportsEnabledProvider.notifier)
                .set(enabled: enabled),
          ),
      ],
    );
  }
}
