import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/properties/domain/region_pack.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'properties_providers.g.dart';

/// The property shown in the app. The MVP shows one property, while the
/// data model already supports several.
@riverpod
Stream<Property?> currentProperty(Ref ref) => ref
    .watch(propertyRepositoryProvider)
    .watchAll()
    .map((properties) => properties.isEmpty ? null : properties.first);

/// The pack of the property on screen; Ukraine until one exists.
@riverpod
Future<RegionPack> regionPack(Ref ref) async => RegionPack.forCurrency(
  (await ref.watch(currentPropertyProvider.future))?.currency,
);
