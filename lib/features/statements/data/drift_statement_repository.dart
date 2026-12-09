import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/ids/statement_ids.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/statements/domain/statement_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'drift_statement_repository.g.dart';

class DriftStatementRepository implements StatementRepository {
  new(this._db, this._ids, this._clock);

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  @override
  Stream<List<Statement>> watchByProperty(String propertyId) {
    final statements = _db.statements;
    final lines = _db.statementLines;
    final query =
        _db.select(statements).join([
            leftOuterJoin(
              lines,
              lines.statementId.equalsExp(statements.id) &
                  lines.deletedAt.isNull(),
            ),
          ])
          ..addColumns([_paidSum, _lastPaid])
          ..where(
            statements.propertyId.equals(propertyId) &
                statements.deletedAt.isNull(),
          )
          ..orderBy([
            OrderingTerm.asc(statements.period),
            OrderingTerm.asc(lines.position),
          ]);
    return query.watch().map(_group);
  }

  Expression<T> _payments<T extends Object>(
    Expression<T> Function($PaymentsTable p) aggregate,
  ) {
    final p = _db.payments;
    return subqueryExpression<T>(
      _db.selectOnly(p)
        ..addColumns([aggregate(p)])
        ..where(
          p.statementId.equalsExp(_db.statements.id) & p.deletedAt.isNull(),
        ),
    );
  }

  late final Expression<int> _paidSum = _payments((p) => p.amountMinor.sum());

  late final Expression<DateTime> _lastPaid = _payments((p) => p.paidAt.max());

  List<Statement> _group(List<TypedResult> rows) {
    final statements = <String, StatementRow>{};
    final paid = <String, (int?, DateTime?)>{};
    final lines = <String, List<StatementLine>>{};
    for (final row in rows) {
      final statement = row.readTable(_db.statements);
      statements.putIfAbsent(statement.id, () => statement);
      paid.putIfAbsent(
        statement.id,
        () => (row.read(_paidSum), row.read(_lastPaid)),
      );
      final list = lines.putIfAbsent(statement.id, () => []);
      if (row.readTableOrNull(_db.statementLines) case final line?) {
        list.add(_line(line));
      }
    }
    return [
      for (final row in statements.values)
        if (paid[row.id]! case (final sum, final last))
          Statement(
            id: row.id,
            propertyId: row.propertyId,
            period: BillingPeriod.tryParse(row.period)!,
            status: _status(row, sum),
            lines: lines[row.id]!,
            closedAt: row.closedAt,
            paidAt: last,
            paid: sum == null ? null : Money.minor(sum),
          ),
    ];
  }

  /// A closed statement counts as paid once its payments cover the total.
  static StatementStatus _status(StatementRow row, int? paid) {
    final status = StatementStatus.fromDbName(row.status);
    if (status != StatementStatus.closed || paid == null) return status;
    return paid >= (row.totalMinor ?? 0) ? StatementStatus.paid : status;
  }

  static Decimal? _decimal(String? value) =>
      value == null ? null : Decimal.parse(value);

  StatementLine _line(StatementLineRow row) => StatementLine(
    chargeId: row.chargeId,
    title: row.title,
    kind: ChargeKind.fromDbName(row.kind),
    unit: row.unit,
    meterId: row.meterId,
    quantity: _decimal(row.quantity),
    unitPrice: _decimal(row.unitPrice),
    amount: row.amountMinor == null ? null : Money.minor(row.amountMinor!),
    prevValue: _decimal(row.prevValue),
    currValue: _decimal(row.currValue),
    prevReadingId: row.prevReadingId,
    currReadingId: row.currReadingId,
    adjustment: Money.minor(row.adjustmentMinor),
    comment: row.comment,
  );

  StatementLinesCompanion _lineCompanion(
    String statementId,
    StatementLine line,
    int position,
    DateTime now,
  ) => StatementLinesCompanion.insert(
    id: _ids.newId(),
    statementId: statementId,
    chargeId: line.chargeId,
    position: Value(position),
    title: line.title,
    kind: line.kind.dbName,
    unit: line.unit,
    meterId: Value(line.meterId),
    quantity: Value(line.quantity?.toString()),
    unitPrice: Value(line.unitPrice?.toString()),
    amountMinor: Value(line.amount?.minor),
    prevValue: Value(line.prevValue?.toString()),
    currValue: Value(line.currValue?.toString()),
    prevReadingId: Value(line.prevReadingId),
    currReadingId: Value(line.currReadingId),
    adjustmentMinor: Value(line.adjustment.minor),
    comment: Value(line.comment),
    createdAt: now,
    updatedAt: now,
  );

  Future<StatementRow?> _find(String propertyId, BillingPeriod period) =>
      (_db.select(_db.statements)..where(
            (s) =>
                s.propertyId.equals(propertyId) &
                s.period.equals(period.key) &
                s.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  /// The month's row, created as a draft when missing.
  Future<StatementRow> _findOrCreate(
    String propertyId,
    BillingPeriod period,
    DateTime now,
  ) async {
    if (await _find(propertyId, period) case final row?) return row;
    final draft = StatementsCompanion.insert(
      id: StatementIds.of(propertyId, period.key),
      propertyId: propertyId,
      period: period.key,
      status: StatementStatus.draft.dbName,
      createdAt: now,
      updatedAt: now,
    );
    // A deleted row of the month comes back as a fresh draft.
    await _db
        .into(_db.statements)
        .insert(
          draft,
          onConflict: DoUpdate(
            (_) => draft.copyWith(
              createdAt: const Value.absent(),
              totalMinor: const Value(null),
              closedAt: const Value(null),
              deletedAt: const Value(null),
            ),
          ),
        );
    return (await _find(propertyId, period))!;
  }

  Future<void> _deleteLines(String statementId, DateTime now) =>
      (_db.update(_db.statementLines)..where(
            (l) => l.statementId.equals(statementId) & l.deletedAt.isNull(),
          ))
          .write(
            StatementLinesCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
            ),
          );

  Future<List<StatementLineRow>> _lines(String statementId) =>
      (_db.select(_db.statementLines)
            ..where(
              (l) => l.statementId.equals(statementId) & l.deletedAt.isNull(),
            )
            ..orderBy([(l) => OrderingTerm.asc(l.position)]))
          .get();

  @override
  Future<void> setAdjustment({
    required String propertyId,
    required BillingPeriod period,
    required StatementLine line,
    required Money amount,
    String? comment,
  }) => _db.transaction(() async {
    final now = _clock.now();
    final statement = await _findOrCreate(propertyId, period, now);
    if (statement.status != StatementStatus.draft.dbName) {
      throw StateError('Only a draft can be adjusted');
    }
    final existing = [
      for (final row in await _lines(statement.id))
        if (row.chargeId == line.chargeId) row.id,
    ];
    if (existing.isNotEmpty) {
      await (_db.update(
        _db.statementLines,
      )..where((l) => l.id.isIn(existing))).write(
        StatementLinesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    }
    final text = comment?.trim();
    final note = text == null || text.isEmpty ? null : text;
    if (amount.isZero && note == null) return;
    // A draft keeps only what the user typed; the rest is recalculated.
    await _db
        .into(_db.statementLines)
        .insert(
          _lineCompanion(
            statement.id,
            StatementLine(
              chargeId: line.chargeId,
              title: line.title,
              kind: line.kind,
              unit: line.unit,
              meterId: line.meterId,
              adjustment: amount,
              comment: note,
            ),
            0,
            now,
          ),
        );
  });

  @override
  Future<void> close({
    required String propertyId,
    required BillingPeriod period,
    required List<StatementLine> lines,
    required DateTime closedAt,
  }) => _db.transaction(() async {
    if (lines.any((l) => l.issue != null)) {
      throw ArgumentError.value(lines, 'lines', 'has lines without amount');
    }
    final now = _clock.now();
    final statement = await _findOrCreate(propertyId, period, now);
    if (statement.status != StatementStatus.draft.dbName) {
      throw StateError('Already closed');
    }
    await _deleteLines(statement.id, now);
    for (final (i, line) in lines.indexed) {
      await _db
          .into(_db.statementLines)
          .insert(_lineCompanion(statement.id, line, i, now));
    }
    final total = Money.sum([for (final l in lines) l.total!]);
    await (_db.update(
      _db.statements,
    )..where((s) => s.id.equals(statement.id))).write(
      StatementsCompanion(
        status: Value(StatementStatus.closed.dbName),
        totalMinor: Value(total.minor),
        closedAt: Value(closedAt),
        updatedAt: Value(now),
      ),
    );
  });

  @override
  Future<void> reopen(String statementId) => _db.transaction(() async {
    final now = _clock.now();
    final adjusted = [
      for (final row in await _lines(statementId))
        if (row.adjustmentMinor != 0 || row.comment != null) row,
    ];
    await _deleteLines(statementId, now);
    for (final row in adjusted) {
      final line = _line(row);
      await _db
          .into(_db.statementLines)
          .insert(
            _lineCompanion(
              statementId,
              StatementLine(
                chargeId: line.chargeId,
                title: line.title,
                kind: line.kind,
                unit: line.unit,
                meterId: line.meterId,
                adjustment: line.adjustment,
                comment: line.comment,
              ),
              0,
              now,
            ),
          );
    }
    await (_db.update(
      _db.statements,
    )..where((s) => s.id.equals(statementId))).write(
      StatementsCompanion(
        status: Value(StatementStatus.draft.dbName),
        totalMinor: const Value(null),
        closedAt: const Value(null),
        updatedAt: Value(now),
      ),
    );
    await _deletePayments(statementId, now);
  });

  @override
  Future<void> addPayment(
    String statementId, {
    required DateTime paidAt,
    required Money amount,
  }) => _db.transaction(() async {
    if (amount.isNegative || amount.isZero) {
      throw ArgumentError.value(amount, 'amount', 'must be positive');
    }
    final row = await (_db.select(
      _db.statements,
    )..where((s) => s.id.equals(statementId))).getSingleOrNull();
    if (row == null || row.status == StatementStatus.draft.dbName) {
      throw StateError('Only a closed statement can be paid');
    }
    // Only a new row: the statement itself is not touched, so payments
    // made on two devices add up after sync.
    final now = _clock.now();
    await _db
        .into(_db.payments)
        .insert(
          PaymentsCompanion.insert(
            id: _ids.newId(),
            statementId: statementId,
            paidAt: paidAt,
            amountMinor: amount.minor,
            createdAt: now,
            updatedAt: now,
          ),
        );
  });

  @override
  Future<void> clearPayments(String statementId) =>
      _deletePayments(statementId, _clock.now());

  Future<void> _deletePayments(String statementId, DateTime now) =>
      (_db.update(_db.payments)..where(
            (p) => p.statementId.equals(statementId) & p.deletedAt.isNull(),
          ))
          .write(
            PaymentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
}

@Riverpod(keepAlive: true)
StatementRepository statementRepository(Ref ref) => DriftStatementRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
