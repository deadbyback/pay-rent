import 'package:pay_rent/core/time/calendar_date.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/statements/data/drift_statement_repository.dart';
import 'package:pay_rent/features/statements/domain/bill_change.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/domain/statement_calculator.dart';
import 'package:pay_rent/features/tariffs/presentation/tariffs_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'statements_providers.g.dart';

/// Readings of the current property by meter id, oldest first.
@riverpod
Stream<Map<String, List<Reading>>> propertyReadings(Ref ref) async* {
  final property = await ref.watch(currentPropertyProvider.future);
  if (property == null) {
    yield const {};
    return;
  }
  yield* ref.watch(readingRepositoryProvider).watchByProperty(property.id).map((
    readings,
  ) {
    final byMeter = <String, List<Reading>>{};
    for (final r in readings) {
      byMeter.putIfAbsent(r.meterId, () => []).add(r);
    }
    return byMeter;
  });
}

/// Stored statements of the current property, oldest month first.
@riverpod
Stream<List<Statement>> statementRecords(Ref ref) async* {
  final property = await ref.watch(currentPropertyProvider.future);
  if (property == null) {
    yield const [];
    return;
  }
  yield* ref.watch(statementRepositoryProvider).watchByProperty(property.id);
}

/// The month that contains today.
@riverpod
BillingPeriod currentPeriod(Ref ref) =>
    BillingPeriod.containing(ref.watch(clockProvider).now().toCalendarDate());

/// The statement of the month [periodKey] (`YYYY-MM`): the stored one once
/// closed, otherwise calculated from readings and tariffs. `null` without
/// a property.
@riverpod
Future<Statement?> statement(Ref ref, String periodKey) async {
  final property = await ref.watch(currentPropertyProvider.future);
  final period = BillingPeriod.tryParse(periodKey);
  if (property == null || period == null) return null;
  final records = await ref.watch(statementRecordsProvider.future);
  final record = records.where((s) => s.period == period).firstOrNull;
  if (record != null && !record.isDraft) return record;

  final lines = calculateStatement(
    property: property,
    period: period,
    meters: await ref.watch(allMetersProvider.future),
    readings: await ref.watch(propertyReadingsProvider.future),
    charges: await ref.watch(chargesProvider.future),
    adjustments: {
      for (final line in record?.lines ?? const <StatementLine>[])
        line.chargeId: (amount: line.adjustment, comment: line.comment),
    },
  );
  return Statement(
    id: record?.id,
    propertyId: property.id,
    period: period,
    status: StatementStatus.draft,
    lines: lines,
  );
}

/// Months that can have a bill, newest first: from the first meter, price
/// or stored statement up to the current month.
@riverpod
Future<List<BillingPeriod>> billingPeriods(Ref ref) async {
  final current = ref.watch(currentPeriodProvider);
  final starts = [
    for (final m in await ref.watch(allMetersProvider.future))
      BillingPeriod.containing(m.installedAt),
    for (final c in await ref.watch(chargesProvider.future))
      if (c.rates.firstOrNull case final rate?)
        BillingPeriod.containing(rate.validFrom),
    for (final s in await ref.watch(statementRecordsProvider.future)) s.period,
  ];
  var first = current;
  for (final start in starts) {
    if (start.isBefore(first)) first = start;
  }
  return [for (var p = current; !p.isBefore(first); p = p.previous) p];
}

/// How the bill of [periodKey] changed against the month before; `null`
/// when either month has nothing to compare.
@riverpod
Future<BillChange?> billChange(Ref ref, String periodKey) async {
  final current = await ref.watch(statementProvider(periodKey).future);
  final period = BillingPeriod.tryParse(periodKey);
  if (current == null || period == null) return null;
  final previous = await ref.watch(
    statementProvider(period.previous.key).future,
  );
  return previous == null ? null : compareBills(current, previous);
}
