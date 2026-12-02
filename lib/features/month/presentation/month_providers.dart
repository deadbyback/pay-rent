import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/month/domain/meter_round.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'month_providers.g.dart';

/// The meter round of the month [periodKey] for the current property.
@riverpod
Future<MeterRound> meterRoundOf(Ref ref, String periodKey) async => meterRound(
  meters: await ref.watch(allMetersProvider.future),
  readings: await ref.watch(propertyReadingsProvider.future),
  period: BillingPeriod.tryParse(periodKey)!,
);
