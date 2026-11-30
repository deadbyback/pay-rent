import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:pay_rent/core/money/money_format.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Texts of an exported bill in the document's language, shared by the
/// PDF and the image.
class BillTexts {
  new(this.l10n)
    : money = MoneyFormat(l10n.localeName),
      _date = DateFormat.yMMMd(l10n.localeName),
      _short = DateFormat.MMMd(l10n.localeName),
      _time = DateFormat.Hm(l10n.localeName);

  final AppLocalizations l10n;
  final MoneyFormat money;
  final DateFormat _date;
  final DateFormat _short;
  final DateFormat _time;

  String get locale => l10n.localeName;

  String date(DateTime value) => _date.format(value);

  /// `Nov 12`: reading dates inside a month.
  String shortDate(DateTime value) => _short.format(value);

  /// `Nov 29, 2026, 14:05`: when a photo was taken.
  String dateTime(DateTime value) {
    final local = value.toLocal();
    return '${_date.format(local)}, ${_time.format(local)}';
  }

  String period(Statement s) => l10n.periodName(s.period);

  /// `Electricity · No. 12345`.
  String meterName(Meter meter) => [
    l10n.meterTypeName(meter.type),
    if (meter.serial case final serial? when serial.isNotEmpty)
      l10n.meterSerialShort(serial),
  ].join(' · ');

  String unit(Meter meter) => l10n.unitLabel(meter.unit);

  /// A meter value, with the night zone on a second line.
  String values(Decimal day, Decimal? night) {
    final dayText = formatDecimal(day, locale);
    if (night == null) return dayText;
    return '$dayText ${l10n.docDay}\n${formatDecimal(night, locale)} '
        '${l10n.docNight}';
  }

  String usage(MeterReadingRow row) {
    final unit = this.unit(row.meter);
    final day = '${formatDecimal(row.usage, locale)} $unit'.trim();
    if (row.usageNight case final night?) {
      return '$day ${l10n.docDay}\n'
              '${formatDecimal(night, locale)} $unit ${l10n.docNight}'
          .trim();
    }
    return day;
  }

  /// How a line was computed, its issue, and its adjustment.
  String lineDetail(StatementLine line) => [
    if (line.issue case final issue?)
      l10n.lineIssueText(issue)
    else if (l10n.lineDetail(line) case final d when d.isNotEmpty)
      d,
    if (line.isAdjusted)
      [
        l10n.statementAdjustment(
          '${line.adjustment.isNegative ? '' : '+'}'
          '${money.format(line.adjustment)}',
        ),
        ?line.comment,
      ].join(' · '),
  ].join('\n');

  String lineTotal(StatementLine line) => switch (line.total) {
    final total? => money.format(total),
    null => '—',
  };

  /// `Paid ₴70.53 of ₴730.53 · ₴660.00 left to pay`, or `null` for a
  /// draft.
  String? payment(Statement s) {
    final state = s.paymentState;
    if (state == null) return null;
    return [
      l10n.paymentStateName(state),
      l10n.statementPaidOf(money.format(s.paidTotal), money.format(s.total)),
      switch (state) {
        PaymentState.unpaid || PaymentState.underpaid =>
          l10n.statementLeftToPay(money.format(s.balance)),
        PaymentState.overpaid => l10n.statementOverpaidBy(
          money.format(-s.balance),
        ),
        PaymentState.paid => null,
      },
    ].nonNulls.join(' · ');
  }
}
