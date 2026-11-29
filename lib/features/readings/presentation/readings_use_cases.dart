import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/replace_meter.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'readings_use_cases.g.dart';

@riverpod
ReplaceMeter replaceMeter(Ref ref) => ReplaceMeter(
  ref.watch(meterRepositoryProvider),
  ref.watch(readingRepositoryProvider),
  ref.watch(chargeRepositoryProvider),
  ref.watch(transactionRunnerProvider),
);
