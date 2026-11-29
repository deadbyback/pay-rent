import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/widgets/empty_state.dart';
import 'package:pay_rent/l10n/l10n.dart';

class BillsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navBills)),
      body: EmptyState(
        icon: Symbols.receipt_long_rounded,
        title: l10n.billsEmptyTitle,
        message: l10n.billsEmptyBody,
      ),
    );
  }
}
