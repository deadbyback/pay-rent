import 'package:pay_rent/features/export/domain/bill_document.dart';
import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/properties/presentation/properties_providers.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/statements/presentation/statements_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'export_providers.g.dart';

/// What the exported bill of [periodKey] shows; `null` without a
/// property or a statement.
@riverpod
Future<BillDocument?> billDocument(Ref ref, String periodKey) async {
  final property = await ref.watch(currentPropertyProvider.future);
  final statement = await ref.watch(statementProvider(periodKey).future);
  if (property == null || statement == null) return null;
  final readings = await ref.watch(propertyReadingsProvider.future);
  final photoRepository = ref.watch(photoRepositoryProvider);
  final photos = <String, EvidencePhoto>{};
  for (final list in readings.values) {
    for (final reading in list) {
      final photoId = reading.photoId;
      if (photoId == null || !statement.period.includes(reading.takenAt)) {
        continue;
      }
      final photo = await photoRepository.findById(photoId);
      if (photo == null) continue;
      photos[reading.id] = EvidencePhoto(
        path: await photoRepository.absolutePath(photo),
        takenAt: photo.takenAt,
        readingId: reading.id,
        sha256: photo.sha256,
      );
    }
  }
  return buildBillDocument(
    property: property,
    statement: statement,
    meters: await ref.watch(allMetersProvider.future),
    readings: readings,
    photos: photos,
  );
}

/// The language bills are exported in (FR-25), remembered between
/// exports. `null` until chosen: the app language is used.
@Riverpod(keepAlive: true)
class ExportLanguageController extends _$ExportLanguageController {
  @override
  AppLanguage? build() => ref.watch(settingsRepositoryProvider).exportLanguage;

  /// `null` follows the app language.
  Future<void> select(AppLanguage? language) async {
    state = language;
    await ref.read(settingsRepositoryProvider).setExportLanguage(language);
  }
}
