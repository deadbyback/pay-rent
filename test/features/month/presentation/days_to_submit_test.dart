import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/month/presentation/widgets/month_plates.dart';
import 'package:pay_rent/features/statements/domain/billing_period.dart';
import 'package:pay_rent/features/suppliers/domain/submission_rules.dart';

void main() {
  final period = BillingPeriod.of(2026, 11);
  final today = DateTime(2026, 11, 19, 15);

  SubmissionStatus status(SubmissionState state, int endDay) =>
      SubmissionStatus(
        state: state,
        windowStart: DateTime.utc(2026, 11, endDay - 5),
        windowEnd: DateTime.utc(2026, 11, endDay),
      );

  test('counts to the end of the month without suppliers', () {
    expect(daysToSubmit(today: today, period: period, statuses: const []), 11);
  });

  test('counts to the earliest window not sent yet', () {
    expect(
      daysToSubmit(
        today: today,
        period: period,
        statuses: [
          status(SubmissionState.due, 25),
          status(SubmissionState.sent, 20),
          status(SubmissionState.notSent, 28),
          null,
        ],
      ),
      6,
    );
  });

  test('ignores windows already over and never goes below zero', () {
    expect(
      daysToSubmit(
        today: DateTime(2026, 11, 30),
        period: period,
        statuses: [status(SubmissionState.due, 25)],
      ),
      0,
    );
  });
}
