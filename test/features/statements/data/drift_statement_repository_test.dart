import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/db/app_database.dart';
import 'package:pay_rent/core/ids/statement_ids.dart';
import 'package:pay_rent/core/money/money.dart';
import 'package:pay_rent/features/properties/data/drift_property_repository.dart';
import 'package:pay_rent/features/properties/domain/property.dart';
import 'package:pay_rent/features/statements/data/drift_statement_repository.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/statements/domain/statement.dart';
import 'package:pay_rent/features/tariffs/data/drift_charge_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftStatementRepository statements;
  late Property property;
  late StatementLine rent;
  final november = BillingPeriod.of(2026, 11);

  setUp(() async {
    db = createTestDatabase();
    final ids = SequentialIdGenerator();
    final clock = FakeClock(testNow);
    property = await DriftPropertyRepository(
      db,
      ids,
      clock,
    ).create(const PropertyDraft(name: 'Flat', role: PropertyRole.tenant));
    final charge = await DriftChargeRepository(db, ids, clock).create(
      ChargeDraft(
        propertyId: property.id,
        kind: ChargeKind.fixed,
        title: 'Rent',
        price: Decimal.parse('12000'),
        validFrom: DateTime.utc(2026),
      ),
    );
    statements = DriftStatementRepository(db, ids, clock);
    rent = StatementLine(
      chargeId: charge.id,
      title: 'Rent',
      kind: ChargeKind.fixed,
      unit: QuantityUnits.month,
      quantity: Decimal.one,
      unitPrice: Decimal.parse('12000'),
      amount: const Money.minor(1200000),
    );
  });

  tearDown(() => db.close());

  Future<Statement?> stored() async =>
      (await statements.watchByProperty(property.id).first).singleOrNull;

  test(
    'an adjustment creates a draft that keeps only what was typed',
    () async {
      await statements.setAdjustment(
        propertyId: property.id,
        period: november,
        line: rent,
        amount: const Money.minor(-50000),
        comment: ' Discount ',
      );

      final draft = (await stored())!;
      expect(draft.status, StatementStatus.draft);
      expect(draft.period, november);
      final line = draft.lines.single;
      expect(
        (line.adjustment, line.comment),
        (const Money.minor(-50000), 'Discount'),
      );
      expect(line.amount, isNull);

      await statements.setAdjustment(
        propertyId: property.id,
        period: november,
        line: rent,
        amount: Money.zero,
      );
      expect((await stored())!.lines, isEmpty);
    },
  );

  test('close stores a snapshot, reopen keeps the adjustments', () async {
    await statements.close(
      propertyId: property.id,
      period: november,
      lines: [rent.copyWith(adjustment: const Money.minor(-100), comment: 'x')],
      closedAt: testNow,
    );
    final closed = (await stored())!;
    expect(closed.status, StatementStatus.closed);
    expect(closed.closedAt, testNow);
    expect(closed.lines.single.amount, const Money.minor(1200000));
    expect(closed.total, const Money.minor(1199900));
    expect((await db.select(db.statements).getSingle()).totalMinor, 1199900);
    await expectLater(
      statements.setAdjustment(
        propertyId: property.id,
        period: november,
        line: rent,
        amount: Money.zero,
      ),
      throwsStateError,
    );

    await statements.reopen(closed.id!);
    final draft = (await stored())!;
    expect(draft.status, StatementStatus.draft);
    expect(draft.closedAt, isNull);
    expect(draft.lines.single.amount, isNull);
    expect(draft.lines.single.adjustment, const Money.minor(-100));
  });

  test('a month with missing amounts cannot be closed', () {
    expect(
      statements.close(
        propertyId: property.id,
        period: november,
        lines: [rent.copyWith(amount: null, issue: LineIssue.missingArea)],
        closedAt: testNow,
      ),
      throwsArgumentError,
    );
  });

  test('adds up payments and clears them', () async {
    await statements.close(
      propertyId: property.id,
      period: november,
      lines: [rent],
      closedAt: testNow,
    );
    final id = (await stored())!.id!;
    await statements.addPayment(
      id,
      paidAt: DateTime.utc(2026, 12, 5),
      amount: const Money.minor(200000),
    );
    final part = (await stored())!;
    expect(part.status, StatementStatus.closed);
    expect(part.paymentState, PaymentState.underpaid);
    expect(part.balance, const Money.minor(1000000));

    await statements.addPayment(
      id,
      paidAt: DateTime.utc(2026, 12, 3),
      amount: const Money.minor(1000000),
    );
    final paid = (await stored())!;
    expect(paid.status, StatementStatus.paid);
    expect(paid.paymentState, PaymentState.paid);
    expect(
      (paid.paidAt, paid.paid),
      (DateTime.utc(2026, 12, 5), const Money.minor(1200000)),
    );

    await statements.addPayment(
      id,
      paidAt: DateTime.utc(2026, 12, 6),
      amount: const Money.minor(100),
    );
    final over = (await stored())!;
    expect(over.paymentState, PaymentState.overpaid);
    expect(over.paidAt, DateTime.utc(2026, 12, 6));

    await statements.clearPayments(id);
    final unpaid = (await stored())!;
    expect((unpaid.status, unpaid.paidAt), (StatementStatus.closed, null));
    expect(unpaid.paymentState, PaymentState.unpaid);
  });

  test('a draft cannot be paid', () async {
    await statements.setAdjustment(
      propertyId: property.id,
      period: november,
      line: rent,
      amount: const Money.minor(100),
    );
    expect(
      statements.addPayment(
        (await stored())!.id!,
        paidAt: testNow,
        amount: const Money.minor(100),
      ),
      throwsStateError,
    );
  });

  test('a statement id is derived from the property and month', () async {
    await statements.setAdjustment(
      propertyId: property.id,
      period: november,
      line: rent,
      amount: const Money.minor(100),
    );
    expect((await stored())!.id, StatementIds.of(property.id, '2026-11'));
    expect(
      StatementIds.of(property.id, '2026-11'),
      isNot(StatementIds.of(property.id, '2026-12')),
    );
  });

  test('a payment is a new row and the open bill updates', () async {
    await statements.close(
      propertyId: property.id,
      period: november,
      lines: [rent],
      closedAt: testNow,
    );
    final id = (await stored())!.id!;
    final before = await db.select(db.statements).getSingle();
    final states = statements
        .watchByProperty(property.id)
        .map((list) => list.single.paymentState);
    final expectation = expectLater(
      states,
      emitsInOrder([PaymentState.unpaid, PaymentState.underpaid]),
    );
    await Future<void>.delayed(Duration.zero);
    await statements.addPayment(
      id,
      paidAt: DateTime.utc(2026, 12, 5),
      amount: const Money.minor(100),
    );
    await expectation;

    expect(await db.select(db.statements).getSingle(), before);
    final payment = await db.select(db.payments).getSingle();
    expect((payment.statementId, payment.amountMinor), (id, 100));
  });
}
