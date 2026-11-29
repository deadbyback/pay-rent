import 'package:pay_rent/features/meters/presentation/meters_providers.dart';
import 'package:pay_rent/features/readings/data/drift_photo_repository.dart';
import 'package:pay_rent/features/readings/data/drift_reading_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_rules.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'readings_providers.g.dart';

/// Readings of a meter, oldest first.
@riverpod
Stream<List<Reading>> meterReadings(Ref ref, String meterId) =>
    ref.watch(readingRepositoryProvider).watchByMeter(meterId);

/// Readings of a meter with their consumption, oldest first.
@riverpod
Future<List<ReadingUsage>> meterUsage(Ref ref, String meterId) async {
  final meter = await ref.watch(meterProvider(meterId).future);
  final readings = await ref.watch(meterReadingsProvider(meterId).future);
  return meter == null ? const [] : usageHistory(meter, readings);
}

/// Absolute file path of a stored photo, or `null` if it is gone.
@riverpod
Future<String?> photoPath(Ref ref, String photoId) async {
  final photos = ref.watch(photoRepositoryProvider);
  final photo = await photos.findById(photoId);
  return photo == null ? null : await photos.absolutePath(photo);
}
