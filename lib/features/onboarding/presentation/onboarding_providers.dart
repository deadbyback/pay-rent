import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/features/meters/data/drift_meter_repository.dart';
import 'package:pay_rent/features/onboarding/domain/set_up_property.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_providers.g.dart';

@riverpod
SetUpProperty setUpProperty(Ref ref) => SetUpProperty(
  ref.watch(propertyRepositoryProvider),
  ref.watch(meterRepositoryProvider),
  ref.watch(transactionRunnerProvider),
);
