import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Home tab: the current month of the current property.
class MonthScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final property = ref.watch(currentPropertyProvider);
    return Scaffold(
      appBar: AppBar(title: Text(property.value?.name ?? l10n.navMonth)),
      body: switch (property) {
        AsyncData(value: null) => EmptyState(
          icon: Symbols.home_rounded,
          title: l10n.monthEmptyTitle,
          message: l10n.monthEmptyBody,
        ),
        // The month overview arrives in stage 1.
        AsyncData() => const SizedBox.shrink(),
        AsyncError() => EmptyState(
          icon: Symbols.error_rounded,
          title: l10n.errorGeneric,
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
