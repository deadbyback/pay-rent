import 'package:decimal/decimal.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';

/// Spreadsheet tables of a property (CSV, RFC 4180): readings, bill lines
/// and month totals with payments. Numbers use a dot and dates are ISO,
/// so any spreadsheet reads them the same way.
abstract final class CsvExport {
  /// Lets Excel see UTF-8, so Cyrillic titles stay readable.
  static const bom = '﻿';

  static String _cell(Object? value) {
    final text = switch (value) {
      null => '',
      final DateTime d => _date(d),
      final Money m => _money(m),
      final Decimal d => d.toString(),
      _ => value.toString(),
    };
    final quote = RegExp(r'[",\r\n]').hasMatch(text);
    return quote ? '"${text.replaceAll('"', '""')}"' : text;
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String _money(Money m) {
    final sign = m.isNegative ? '-' : '';
    final minor = m.minor.abs();
    return '$sign${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')}';
  }

  static String _table(List<String> header, Iterable<List<Object?>> rows) {
    final out = StringBuffer(bom)..write('${header.join(',')}\r\n');
    for (final row in rows) {
      out.write('${row.map(_cell).join(',')}\r\n');
    }
    return out.toString();
  }

  /// Every reading with its consumption, oldest first per meter.
  static String readings(
    List<Meter> meters,
    Map<String, List<Reading>> readings,
  ) => _table(
    [
      'date',
      'meter',
      'serial',
      'unit',
      'value',
      'value_night',
      'usage',
      'usage_night',
      'source',
      'note',
    ],
    [
      for (final meter in meters)
        for (final u in usageHistory(meter, readings[meter.id] ?? const []))
          [
            u.reading.takenAt,
            meter.type.dbName,
            meter.serial,
            meter.unit,
            u.reading.value,
            u.reading.valueNight,
            u.usage,
            u.usageNight,
            u.reading.source.dbName,
            u.reading.note,
          ],
    ],
  );

  /// Each month's lines: what was billed and how.
  static String billLines(List<Statement> statements) => _table(
    [
      'month',
      'charge',
      'kind',
      'quantity',
      'unit',
      'price',
      'amount',
      'adjustment',
      'comment',
      'total',
    ],
    [
      for (final s in statements)
        for (final line in s.lines)
          [
            s.period.key,
            line.title,
            line.kind.dbName,
            line.quantity,
            line.unit,
            line.unitPrice,
            line.amount,
            line.adjustment,
            line.comment,
            line.total,
          ],
    ],
  );

  /// Each month's total, status and payments.
  static String payments(List<Statement> statements) => _table(
    ['month', 'status', 'total', 'paid', 'paid_on', 'balance'],
    [
      for (final s in statements)
        [
          s.period.key,
          s.status.dbName,
          s.total,
          s.paidTotal,
          s.paidAt,
          s.balance,
        ],
    ],
  );
}
