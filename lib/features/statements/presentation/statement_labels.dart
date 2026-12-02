import 'package:intl/intl.dart' show DateFormat;
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Localized texts of statements.
extension StatementLabels on AppLocalizations {
  /// `November 2026`, `Листопад 2026`.
  String periodName(BillingPeriod period) {
    final text = DateFormat('LLLL y', localeName).format(period.start);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  String paymentStateName(PaymentState state) => switch (state) {
    PaymentState.unpaid => statementStatusUnpaid,
    PaymentState.underpaid => statementStatusUnderpaid,
    PaymentState.paid => statementStatusPaid,
    PaymentState.overpaid => statementStatusOverpaid,
  };

  String lineIssueText(LineIssue issue) => switch (issue) {
    LineIssue.missingReading => statementMissingReading,
    LineIssue.missingArea => statementMissingArea,
    LineIssue.missingCapacity => statementMissingCapacity,
  };

  /// How a line's amount was computed, for example
  /// `107.5 → 111 m³ · 3.5 × ₴30.384`, or `1200 m³/yr ÷ 12 × ₴1.788` for
  /// gas distribution.
  String lineDetail(StatementLine line) {
    final money = MoneyFormat(localeName);
    final unit = unitLabel(line.unit);
    final price = switch (line.unitPrice) {
      final p? => money.formatPrice(p),
      null => '',
    };
    final quantity = line.quantity;
    if (quantity == null) return '';
    final amount = '${formatDecimal(quantity, localeName)} × $price';
    return switch (line.kind) {
      ChargeKind.perUnit => [
        if ((line.prevValue, line.currValue) case (final p?, final c?))
          '${formatDecimal(p, localeName)} → ${formatDecimal(c, localeName)}'
                  ' $unit'
              .trim(),
        '${formatUsage(quantity, localeName)} $unit × $price',
      ].join(' · '),
      ChargeKind.perArea =>
        '${formatDecimal(quantity, localeName)} $unit '
            '× $price',
      ChargeKind.fixed => '$price/$unit',
      ChargeKind.perPerson => amount,
      ChargeKind.perCapacity =>
        '${formatDecimal(quantity, localeName)} $unit ÷ 12 × $price',
    };
  }
}
