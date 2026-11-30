import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/suppliers/domain/submission.dart';
import 'package:pay_rent/features/suppliers/domain/submission_repository.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_submission_repository.g.dart';

extension on SubmissionRow {
  Submission toDomain() => Submission(
    id: id,
    meterId: meterId,
    readingId: readingId,
    submittedAt: submittedAt,
    channel: channel == null ? null : ChannelKind.fromName(channel!),
    confirmation: confirmation,
    photoId: photoId,
  );
}

class DriftSubmissionRepository implements SubmissionRepository {
  new(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  List<OrderingTerm Function($SubmissionsTable)> get _newestFirst => [
    (s) => OrderingTerm.desc(s.submittedAt),
    (s) => OrderingTerm.desc(s.createdAt),
  ];

  @override
  Stream<List<Submission>> watchByMeter(String meterId) =>
      (_db.select(_db.submissions)
            ..where((s) => s.meterId.equals(meterId) & s.deletedAt.isNull())
            ..orderBy(_newestFirst))
          .watch()
          .map((rows) => [for (final row in rows) row.toDomain()]);

  @override
  Stream<List<Submission>> watchByProperty(String propertyId) {
    final s = _db.submissions;
    final m = _db.meters;
    final query = _db.select(s).join([innerJoin(m, m.id.equalsExp(s.meterId))])
      ..where(
        m.propertyId.equals(propertyId) &
            m.deletedAt.isNull() &
            s.deletedAt.isNull(),
      )
      ..orderBy([
        OrderingTerm.desc(s.submittedAt),
        OrderingTerm.desc(s.createdAt),
      ]);
    return query.watch().map(
      (rows) => [for (final row in rows) row.readTable(s).toDomain()],
    );
  }

  @override
  Future<Submission> create(SubmissionDraft draft) async {
    final submission = Submission(
      id: _ids.newId(),
      meterId: draft.meterId,
      readingId: draft.readingId,
      submittedAt: draft.submittedAt,
      channel: draft.channel,
      confirmation: draft.confirmation,
      photoId: draft.photoId,
    );
    final now = _clock.now();
    await _db
        .into(_db.submissions)
        .insert(
          SubmissionsCompanion.insert(
            id: submission.id,
            meterId: submission.meterId,
            readingId: submission.readingId,
            submittedAt: submission.submittedAt,
            channel: Value(submission.channel?.name),
            confirmation: Value(submission.confirmation),
            photoId: Value(submission.photoId),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return submission;
  }

  @override
  Future<void> delete(String id) async {
    final now = _clock.now();
    await (_db.update(_db.submissions)..where((s) => s.id.equals(id))).write(
      SubmissionsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}

@Riverpod(keepAlive: true)
SubmissionRepository submissionRepository(Ref ref) => DriftSubmissionRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
