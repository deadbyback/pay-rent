import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/l10n/l10n.dart';

class MetersScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMeters)),
      body: EmptyState(
        icon: Symbols.speed_rounded,
        title: l10n.metersEmptyTitle,
        message: l10n.metersEmptyBody,
      ),
    );
  }
}
