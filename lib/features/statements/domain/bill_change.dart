import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/domain/statement_calculator.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

/// What moved a bill against the month before.
enum ChangeCause {
  /// More or less was used, at last month's price.
  usage,

  /// Prices changed, on this month's quantities.
  tariff,

  /// Fixed charges and others without a quantity, such as a subscription
  /// fee, changed.
  fixed,

  /// Charges billed this month and not the month before.
  added,

  /// Charges billed the month before and not this month.
  removed,

  /// Manual adjustments differ.
  adjustments,
}

/// One cause's share of the change and the line that moved it most.
class CauseShare {
  const new({required this.amount, required this.mainLine});

  final Money amount;

  /// Title of the line with the largest share of [amount].
  final String mainLine;
}

/// The difference between two months' bills, split by cause.
class BillChange {
  const new({
    required this.difference,
    required this.causes,
    required this.incomplete,
  });

  /// Sum of [causes]: the change over the lines both months price.
  final Money difference;

  /// The causes that moved the bill, largest first; zero ones left out.
  final Map<ChangeCause, CauseShare> causes;

  /// Some line had no amount in one of the months and was left out.
  final bool incomplete;
}

/// Splits [current] − [previous] by cause, matching lines by charge.
/// `null` when [previous] has no line with an amount.
///
/// A metered line's change is split into usage, the quantity change at
/// last month's price, and tariff, the rest, so the parts always add up
/// to the change in kopiykas.
BillChange? compareBills(Statement current, Statement previous) {
  if (previous.lines.every((l) => l.total == null)) return null;
  final before = {for (final l in previous.lines) l.chargeId: l};
  final now = {for (final l in current.lines) l.chargeId: l};
  final parts = <ChangeCause, List<(Money, String)>>{};
  var incomplete = false;

  void add(ChangeCause cause, Money amount, String title) {
    if (!amount.isZero) parts.putIfAbsent(cause, () => []).add((amount, title));
  }

  for (final line in current.lines) {
    final old = before[line.chargeId];
    if (old == null) {
      if (line.total case final total?) {
        add(ChangeCause.added, total, line.title);
      } else {
        incomplete = true;
      }
      continue;
    }
    add(ChangeCause.adjustments, line.adjustment - old.adjustment, line.title);
    final (a0, a1) = (old.amount, line.amount);
    if (a0 == null || a1 == null) {
      if (a0 != a1) incomplete = true;
      continue;
    }
    final (q0, p0, q1) = (old.quantity, old.unitPrice, line.quantity);
    if (line.kind == ChargeKind.fixed ||
        q0 == null ||
        p0 == null ||
        q1 == null) {
      add(ChangeCause.fixed, a1 - a0, line.title);
      continue;
    }
    final usage = lineAmount(q1, p0) - lineAmount(q0, p0);
    add(ChangeCause.usage, usage, line.title);
    add(ChangeCause.tariff, a1 - a0 - usage, line.title);
  }
  for (final old in previous.lines) {
    if (now.containsKey(old.chargeId)) continue;
    if (old.total case final total?) {
      add(ChangeCause.removed, -total, old.title);
    }
  }

  int size(Money m) => m.minor.abs();
  final causes = {
    for (final MapEntry(key: cause, value: list) in parts.entries)
      cause: CauseShare(
        amount: Money.sum([for (final (m, _) in list) m]),
        mainLine:
            (list.toList()..sort((a, b) => size(b.$1).compareTo(size(a.$1))))
                .first
                .$2,
      ),
  }..removeWhere((_, share) => share.amount.isZero);
  final sorted = causes.entries.toList()
    ..sort((a, b) => size(b.value.amount).compareTo(size(a.value.amount)));
  return BillChange(
    difference: Money.sum([for (final e in sorted) e.value.amount]),
    causes: Map.fromEntries(sorted),
    incomplete: incomplete,
  );
}
