import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/numbers/decimal_format.dart';
import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/export/presentation/bill_texts.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/meters/presentation/meter_labels.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/presentation/statement_labels.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

/// What a bill message holds: the lines left out and whether meter values
/// go with the meter lines.
class BillMessageOptions {
  const new({this.hiddenCharges = const {}, this.readings = true});

  /// Charge ids of the lines left out.
  final Set<String> hiddenCharges;

  /// Shows `previous → current` on meter lines.
  final bool readings;

  BillMessageOptions copyWith({Set<String>? hiddenCharges, bool? readings}) =>
      BillMessageOptions(
        hiddenCharges: hiddenCharges ?? this.hiddenCharges,
        readings: readings ?? this.readings,
      );
}

String _mark(MeterType? type) => switch (type) {
  MeterType.coldWater => '💧',
  MeterType.hotWater => '♨️',
  MeterType.electricity => '⚡',
  MeterType.gas => '🔥',
  MeterType.heat => '🌡️',
  null => '•',
};

/// A plain-text bill for messengers: each line with its amount and how
/// it was computed (`107.5 → 111 m³ · 3.5 m³ × ₴30.384`), the total of
/// the lines shown, and a signature when [signature] is set.
String buildBillMessage(
  BillDocument doc,
  BillTexts texts, {
  BillMessageOptions options = const BillMessageOptions(),
  bool signature = true,
}) {
  final l10n = texts.l10n;
  final locale = texts.locale;
  final statement = doc.statement;
  final meterTypes = {for (final r in doc.readings) r.meter.id: r.meter.type};
  final shown = [
    for (final line in statement.lines)
      if (!options.hiddenCharges.contains(line.chargeId)) line,
  ];

  String? detail(StatementLine line) {
    if (line.issue case final issue?) return l10n.lineIssueText(issue);
    final quantity = line.quantity;
    final price = line.unitPrice;
    if (quantity == null || price == null) return null;
    final unit = l10n.unitLabel(line.unit);
    return switch (line.kind) {
      ChargeKind.fixed => null,
      ChargeKind.perUnit when !options.readings =>
        '${formatDecimal(quantity, locale)} $unit × '
            '${texts.money.formatPrice(price)}',
      _ => l10n.lineDetail(line),
    };
  }

  final out = StringBuffer()
    ..writeln('${doc.property.name} · ${texts.period(statement)}');
  if (statement.isDraft) out.writeln(l10n.docDraft);
  out.writeln();
  for (final line in shown) {
    out.writeln(
      '${_mark(meterTypes[line.meterId])} ${line.title} — '
      '${texts.lineTotal(line)}',
    );
    if (detail(line) case final d? when d.isNotEmpty) out.writeln('   $d');
    if (line.isAdjusted) {
      final sign = line.adjustment.isNegative ? '' : '+';
      final adjustment = l10n.statementAdjustment(
        '$sign${texts.money.format(line.adjustment)}',
      );
      out.writeln('   ${[adjustment, ?line.comment].join(' · ')}');
    }
  }
  final total = Money.sum([for (final line in shown) ?line.total]);
  final complete = shown.every((line) => line.issue == null);
  out
    ..writeln()
    ..writeln(
      '${complete ? l10n.statementTotal : l10n.statementEstimate}: '
      '${texts.money.format(total)}',
    );
  // Payments cover the whole bill, so they only make sense with it all.
  if (shown.length == statement.lines.length) {
    if (texts.payment(statement) case final payment?) out.writeln(payment);
  }
  if (signature) {
    out
      ..writeln()
      ..writeln(l10n.messageSignature);
  }
  return out.toString().trimRight();
}
