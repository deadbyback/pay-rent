import 'package:pay_rent/features/suppliers/domain/submission.dart';

abstract interface class SubmissionRepository {
  /// Live submissions of a meter, newest first.
  Stream<List<Submission>> watchByMeter(String meterId);

  /// Live submissions of all live meters of a property, newest first.
  Stream<List<Submission>> watchByProperty(String propertyId);

  Future<Submission> create(SubmissionDraft draft);

  /// Soft delete: the row stays and is marked with `deleted_at`.
  Future<void> delete(String id);
}
