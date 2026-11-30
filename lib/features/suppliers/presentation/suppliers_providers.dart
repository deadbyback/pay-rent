import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/readings/presentation/readings_providers.dart';
import 'package:pay_rent/features/suppliers/data/drift_submission_repository.dart';
import 'package:pay_rent/features/suppliers/data/supplier_catalog.dart';
import 'package:pay_rent/features/suppliers/domain/meter_supplier.dart';
import 'package:pay_rent/features/suppliers/domain/submission.dart';
import 'package:pay_rent/features/suppliers/domain/submission_rules.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'suppliers_providers.g.dart';

/// Submissions of a meter, newest first.
@riverpod
Stream<List<Submission>> meterSubmissions(Ref ref, String meterId) =>
    ref.watch(submissionRepositoryProvider).watchByMeter(meterId);

/// When each meter of the current property was last sent to its supplier.
@riverpod
Stream<Map<String, DateTime>> lastSubmitted(Ref ref) async* {
  final property = await ref.watch(currentPropertyProvider.future);
  if (property == null) {
    yield const {};
    return;
  }
  yield* ref
      .watch(submissionRepositoryProvider)
      .watchByProperty(property.id)
      .map((submissions) {
        final last = <String, DateTime>{};
        // Newest first: the first one seen per meter is the latest.
        for (final s in submissions) {
          last.putIfAbsent(s.meterId, () => s.submittedAt);
        }
        return last;
      });
}

/// Where a meter stands with its supplier; `null` without one.
@riverpod
Future<SubmissionStatus?> submissionStatus(Ref ref, String meterId) async {
  final meter = await ref.watch(meterProvider(meterId).future);
  if (meter == null || meter.supplier == null) return null;
  final now = ref.watch(clockProvider).now().toLocal();
  return submissionStatusOf(
    meter: meter,
    readings: await ref.watch(meterReadingsProvider(meterId).future),
    submissions: await ref.watch(meterSubmissionsProvider(meterId).future),
    today: DateTime(now.year, now.month, now.day),
  );
}

/// The supplier's name in [languageCode]: the directory's, or the user's.
String supplierName(
  MeterSupplier supplier,
  SupplierCatalog catalog,
  String languageCode,
) =>
    catalog.byId(supplier.supplierId)?.nameIn(languageCode) ??
    supplier.name ??
    '';

/// Supplier names of the current property's meters, by meter id.
@riverpod
Future<Map<String, String>> meterSupplierNames(
  Ref ref,
  String languageCode,
) async {
  final catalog = await ref.watch(supplierCatalogProvider.future);
  final meters = await ref.watch(allMetersProvider.future);
  return {
    for (final Meter m in meters)
      if (m.supplier case final s?)
        m.id: supplierName(s, catalog, languageCode),
  };
}
