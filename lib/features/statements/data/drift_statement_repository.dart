import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/id_generator.dart';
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

  List<Statement> _group(List<TypedResult> rows) {
    final statements = <String, StatementRow>{};
    final lines = <String, List<StatementLine>>{};
    for (final row in rows) {
      final statement = row.readTable(_db.statements);
      statements.putIfAbsent(statement.id, () => statement);
      final list = lines.putIfAbsent(statement.id, () => []);
      if (row.readTableOrNull(_db.statementLines) case final line?) {
        list.add(_line(line));
      }
    }
    return [
      for (final row in statements.values)
        Statement(
          id: row.id,
          propertyId: row.propertyId,
          period: BillingPeriod.tryParse(row.period)!,
          status: StatementStatus.fromDbName(row.status),
          lines: lines[row.id]!,
          closedAt: row.closedAt,
          paidAt: row.paidAt,
          paid: row.paidMinor == null ? null : Money.minor(row.paidMinor!),
        ),
    ];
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
    final id = _ids.newId();
    await _db
        .into(_db.statements)
        .insert(
          StatementsCompanion.insert(
            id: id,
            propertyId: propertyId,
            period: period.key,
            status: StatementStatus.draft.dbName,
            createdAt: now,
            updatedAt: now,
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
        paidAt: const Value(null),
        paidMinor: const Value(null),
        updatedAt: Value(now),
      ),
    );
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
    final paid = (row.paidMinor ?? 0) + amount.minor;
    final latest = row.paidAt;
    await (_db.update(
      _db.statements,
    )..where((s) => s.id.equals(statementId))).write(
      StatementsCompanion(
        status: Value(
          paid >= (row.totalMinor ?? 0)
              ? StatementStatus.paid.dbName
              : StatementStatus.closed.dbName,
        ),
        paidAt: Value(
          latest != null && latest.isAfter(paidAt) ? latest : paidAt,
        ),
        paidMinor: Value(paid),
        updatedAt: Value(_clock.now()),
      ),
    );
  });

  @override
  Future<void> clearPayments(String statementId) async {
    await (_db.update(_db.statements)..where(
          (s) =>
              s.id.equals(statementId) &
              s.status.equals(StatementStatus.draft.dbName).not(),
        ))
        .write(
          StatementsCompanion(
            status: Value(StatementStatus.closed.dbName),
            paidAt: const Value(null),
            paidMinor: const Value(null),
            updatedAt: Value(_clock.now()),
          ),
        );
  }
}

@Riverpod(keepAlive: true)
StatementRepository statementRepository(Ref ref) => DriftStatementRepository(
  ref.watch(appDatabaseProvider),
  ref.watch(idGeneratorProvider),
  ref.watch(clockProvider),
);
